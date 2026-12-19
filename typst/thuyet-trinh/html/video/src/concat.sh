#!/usr/bin/env bash
# concat.sh <out.mp4> <first (titled, already fades out)> <seg...>: fade the later segments in/out and join.
set -euo pipefail
out=$1; shift
args=(); fc=''; n=0
for f in "$@"; do
  d=$(ffprobe -v error -show_entries format=duration -of csv=p=0 "$f")
  args+=(-i "$f")
  if [ $n -eq 0 ]; then fc+="[0:v]fps=30,settb=1/30,setsar=1[s0];"
  else fc+="[$n:v]fps=30,settb=1/30,setsar=1,fade=t=in:st=0:d=0.4,fade=t=out:st=$(python3 -c "print($d-0.5)"):d=0.5[s$n];"; fi
  n=$((n+1))
done
for i in $(seq 0 $((n-1))); do fc+="[s$i]"; done
fc+="concat=n=$n:v=1:a=0,scale=out_range=limited,format=yuv420p[o]"
ffmpeg -hide_banner -loglevel error -y "${args[@]}" -filter_complex "$fc" -map '[o]' -c:v libx264 -crf 18 -preset slow -profile:v high -pix_fmt yuv420p -color_range tv -movflags +faststart "$out"
