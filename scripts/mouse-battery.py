#!/usr/bin/env python3
"""Battery level of an ATK / VXE wireless mouse on the "NK mouse NANO" dongle (373B:1216).

"BITMOUSE" protocol: a 64-byte output report 08 is written to the HID collection
FF05:0001 and the reply comes back on the same node (based on
Wireless-Device-Battery-Monitor, src/drivers/atk_bitmouse.cpp):

    request  [08][sum of bytes 2..63][72][02][00][01][cmd][01][00 …]
    reply    [08][72][status][seq][00][cmd][01][value …]

cmd 07 is the charge in percent, cmd 0F is 1 while charging.

Prints a single JSON line:
    {"status": "ok", "percent": 85, "charging": false, "name": "…"}
    {"status": "asleep"}    dongle present, mouse did not answer (asleep or off)
    {"status": "noaccess"}  no permission for /dev/hidraw* (udev rule needed)
    {"status": "absent"}    dongle not plugged in
"""
import json
import os
import select
import sys
import time

VENDOR = 0x373B
PRODUCTS = {0x1216}
# Usage Page FF05, Usage 01 in the report descriptor: 06 05 FF 09 01
COLLECTION = bytes([0x06, 0x05, 0xFF, 0x09, 0x01])


def find_node():
    base = "/sys/class/hidraw"
    try:
        names = sorted(os.listdir(base))
    except OSError:
        return None, None
    for name in names:
        dev = os.path.join(base, name, "device")
        try:
            with open(os.path.join(dev, "uevent")) as f:
                info = dict(line.strip().split("=", 1) for line in f if "=" in line)
            _, vid, pid = info.get("HID_ID", "0:0:0").split(":")
            if int(vid, 16) != VENDOR or int(pid, 16) not in PRODUCTS:
                continue
            with open(os.path.join(dev, "report_descriptor"), "rb") as f:
                if COLLECTION not in f.read():
                    continue
            return "/dev/" + name, info.get("HID_NAME", "ATK")
        except (OSError, ValueError):
            continue
    return None, None


def query(fd, cmd, timeout=0.7):
    req = bytearray(64)
    req[0] = 0x08
    req[2] = 0x72
    req[3] = 0x02
    req[5] = 0x01  # target: the mouse behind the dongle
    req[6] = cmd
    req[7] = 0x01  # expected reply length
    req[1] = sum(req[2:]) & 0xFF

    # Drop anything already queued on the node
    while select.select([fd], [], [], 0)[0]:
        os.read(fd, 64)

    os.write(fd, bytes(req))
    deadline = time.monotonic() + timeout
    while True:
        left = deadline - time.monotonic()
        if left <= 0 or not select.select([fd], [], [], left)[0]:
            return None
        r = os.read(fd, 64)
        # The dongle's keyboard reports share this node; skip them
        if len(r) >= 8 and r[0] == 0x08 and r[1] == 0x72 and r[5] == cmd:
            if r[2] == 0xFF:
                return None
            return r[7]


def main():
    node, name = find_node()
    if not node:
        print(json.dumps({"status": "absent"}))
        return
    try:
        fd = os.open(node, os.O_RDWR | os.O_NONBLOCK)
    except PermissionError:
        print(json.dumps({"status": "noaccess", "node": node}))
        return
    except OSError as e:
        print(json.dumps({"status": "error", "message": str(e)}))
        return
    try:
        level = None
        # The first request sometimes only wakes the radio link, so retry once
        for _ in range(2):
            level = query(fd, 0x07)
            if level is not None and 1 <= level <= 100:
                break
            level = None
        if level is None:
            print(json.dumps({"status": "asleep", "name": name}))
            return
        charging = query(fd, 0x0F) == 1
        print(json.dumps({"status": "ok", "percent": level, "charging": charging, "name": name}))
    except OSError as e:
        print(json.dumps({"status": "error", "message": str(e)}))
    finally:
        os.close(fd)


if __name__ == "__main__":
    sys.exit(main())
