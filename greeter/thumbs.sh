#!/bin/sh
# Make thumbnails of the videos in DATA_DIR/backgrounds that have none yet.
#   thumbs.sh DATA_DIR THUMBS_DIR
command -v ffmpeg >/dev/null 2>&1 || exit 0
mkdir -p "$2"
for file in "$1"/backgrounds/*; do
    case $(printf '%s' "${file##*.}" | tr '[:upper:]' '[:lower:]') in
        mp4 | webm | mkv | mov | m4v | avi) ;;
        *) continue ;;
    esac
    out=$2/${file##*/}.jpg
    if [ -s "$out" ] && [ "$out" -nt "$file" ]; then continue; fi
    for at in 1 0; do
        nice -n 19 ffmpeg -nostdin -loglevel quiet -y -ss "$at" -i "$file" \
            -frames:v 1 -vf scale=384:-2 -f image2 "$out.part" </dev/null
        if [ -s "$out.part" ]; then
            mv -f "$out.part" "$out"
            break
        fi
    done
done
