#!/bin/bash
# Build Bunk Babu final reel: 6 video shots cut to the voiceover word timings, 1080x1920.
# usage: bash build.sh OUTNAME
set -e
V="C:/Users/pitan/flow-mcp-out/BunkBabu_video"
A="D:/downloads/cute/bunk babu/Generated Audio December 19, 2026 - 8_00PM.wav"
W="D:/downloads/cute/bunk babu/_build"; mkdir -p "$W"
OUT="D:/downloads/cute/bunk babu/$1.mp4"
# crop 82% (hides Flow sparkle watermark bottom-right), scale to 1080x1920
CROP="crop=iw*0.82:ih*0.82:iw*0.03:ih*0.03,scale=1080:1920:flags=lanczos,setsar=1,fps=30"
seg () { ffmpeg -v error -y -ss $3 -t $4 -i "$2" -an -vf "$CROP,format=yuv420p" -c:v libx264 -crf 16 "$W/s$1.mp4"; }

# cut points sit in the silences between lines (word times from align.py)
seg 1 "$V/scene-01.mp4" 2.60 4.40   # 0.00-4.40  hook VO: sleeps, wakes in panic
seg 2 "$V/scene-02.mp4" 0.30 2.55   # 4.40-6.95  boss: Enti, baaga busy ga unnav?
seg 3 "$V/scene-03.mp4" 0.30 4.40   # 6.95-11.35 Disturb cheyakandi sir ... brain heat
seg 4 "$V/scene-04.mp4" 0.90 1.80   # 11.35-13.15 boss: Good, good! Carry on!
seg 5 "$V/scene-06.mp4" ${E_IN:-0.30} 3.10   # 13.15-16.25 truth reveal: candy game + chai
seg 6 "$V/scene-07.mp4" ${F_IN:-0.30} 3.15   # 16.25-19.40 grin + point: tag cheyandi

ffmpeg -v error -y -i "$W/s1.mp4" -i "$W/s2.mp4" -i "$W/s3.mp4" -i "$W/s4.mp4" -i "$W/s5.mp4" -i "$W/s6.mp4" -i "$A" \
  -filter_complex "[0:v][1:v][2:v][3:v][4:v][5:v]concat=n=6:v=1:a=0,fps=30[v];[6:a]loudnorm=I=-14:TP=-1.5,aresample=44100[a]" \
  -map "[v]" -map "[a]" -t 19.39 -c:v libx264 -profile:v main -level 4.1 -pix_fmt yuv420p -crf 18 \
  -c:a aac -ac 2 -ar 44100 -b:a 192k -movflags +faststart "$W/tmp_out.mp4"
mv -f "$W/tmp_out.mp4" "$OUT"
ffprobe -v error -show_entries format=duration -of csv=p=0 "$OUT"
