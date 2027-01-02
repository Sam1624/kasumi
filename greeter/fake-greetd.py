#!/usr/bin/env python3
"""Stand-in for greetd used by `scripts/greeter.sh preview`.

Speaks the greetd protocol on a socket, accepts the password "demo" and never
starts anything: the command it is asked to run is only printed.

    fake-greetd.py SOCKET
"""
import json
import socketserver
import struct
import sys
import time

PASSWORD = "demo"


class Handler(socketserver.StreamRequestHandler):
    def reply(self, **message):
        data = json.dumps(message).encode()
        self.wfile.write(struct.pack("=I", len(data)) + data)

    def handle(self):
        # Like greetd 0.10: a failed password ends the session worker, yet the
        # session stays until it is cancelled, and that cancel fails.
        dead = False
        while len(head := self.rfile.read(4)) == 4:
            request = json.loads(self.rfile.read(struct.unpack("=I", head)[0]))
            kind = request["type"]
            if kind == "create_session":
                dead = False
                self.reply(type="auth_message", auth_message_type="secret", auth_message="Password: ")
            elif kind == "post_auth_message_response":
                time.sleep(0.7)  # PAM is not instant either
                if request.get("response") == PASSWORD:
                    self.reply(type="success")
                else:
                    dead = True
                    self.reply(type="error", error_type="auth_error", description="pam_authenticate: AUTH_ERR")
            elif kind == "cancel_session" and dead:
                dead = False
                self.reply(type="error", error_type="error", description="unable to send message: Connection refused")
            elif kind == "start_session":
                print("greetd would run:", " ".join(request["cmd"]))
                print("with:", " ".join(request["env"]), flush=True)
                self.reply(type="success")
            else:
                self.reply(type="success")


if __name__ == "__main__":
    with socketserver.UnixStreamServer(sys.argv[1], Handler) as server:
        server.serve_forever()
