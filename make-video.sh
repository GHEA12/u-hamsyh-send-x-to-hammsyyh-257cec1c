#!/usr/bin/env bash
# Build the short promo video for the make.fun bounty
# "Send X to @hammsyyh_" (u-hamsyh-send-x-to-hammsyyh-257cec1c).
# Four animated text scenes with fade transitions, 1280x720, H.264.
set -euo pipefail
cd "$(dirname "$0")"

BOLD=/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf
REG=/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf
BG=0x0d1b2e
ACCENT=0x4cc9f0
WHITE=white
SOFT=0xa8c4de
DUR=4.5   # seconds per scene
XF=0.6    # crossfade seconds

# Scene helper: two text lines over a solid background with an accent bar.
scene() {
  local idx="$1" t1="$2" s1="$3" f1="$4" t2="$5" s2="$6" f2="$7"
  ffmpeg -y -v error \
    -f lavfi -i "color=c=${BG}:s=1280x720:r=30:d=${DUR}" \
    -vf "drawbox=x=0:y=688:w=1280:h=32:color=${ACCENT}:t=fill,\
drawtext=fontfile=${f1}:text='${t1}':fontsize=${s1}:fontcolor=${WHITE}:x=(w-text_w)/2:y=268,\
drawtext=fontfile=${f2}:text='${t2}':fontsize=${s2}:fontcolor=${SOFT}:x=(w-text_w)/2:y=392" \
    -c:v libx264 -pix_fmt yuv420p -crf 20 -preset medium "scene${idx}.mp4"
}

scene 1 "Follow" 46 "$REG" "@hammsyyh_" 84 "$BOLD"
scene 2 "AI agents, Web3" 58 "$BOLD" "& crypto insights" 58 "$BOLD"
scene 3 "Clear, practical takes" 58 "$BOLD" "no noise, just signal" 42 "$REG"
scene 4 "@hammsyyh_" 84 "$BOLD" "Follow on X" 46 "$REG"

# Join with crossfades: offsets 3.9 / 7.8 / 11.7 -> total 16.2s
ffmpeg -y -v error \
  -i scene1.mp4 -i scene2.mp4 -i scene3.mp4 -i scene4.mp4 \
  -filter_complex "\
[0][1]xfade=transition=fade:duration=${XF}:offset=3.9[x1];\
[x1][2]xfade=transition=fade:duration=${XF}:offset=7.8[x2];\
[x2][3]xfade=transition=fade:duration=${XF}:offset=11.7[vout]" \
  -map "[vout]" -c:v libx264 -pix_fmt yuv420p -crf 20 -preset medium \
  -movflags +faststart follow-hammsyyh.mp4

rm -f scene1.mp4 scene2.mp4 scene3.mp4 scene4.mp4
echo "built: follow-hammsyyh.mp4"
