#!/bin/bash
# App icons and launch pictures: ブイちゃん on brand green. Needs ffmpeg.
set -euo pipefail
cd "$(dirname "$0")/.."

pig=handoff/assets/png/characters/baby/full_front.png
res=android/app/src/main/res
ios=ios/Runner/Assets.xcassets
green=0x61BD38
# Trims the picture's empty margin.
crop=$(ffmpeg -hide_banner -loop 1 -i "$pig" -frames:v 5 \
  -vf "alphaextract,cropdetect=limit=8:round=2:skip=0" -f null - 2>&1 |
  grep -o 'crop=[0-9:]*' | tail -1)
[ -n "$crop" ]

# on_green <size> <pig width> <output>
on_green() {
  ffmpeg -loglevel error -y -f lavfi -i "color=$green:s=$1x$1,format=rgb24" -i "$pig" \
    -filter_complex "[1]$crop,scale=$2:-1:flags=lanczos[p];[0][p]overlay=(W-w)/2:(H-h)/2:format=rgb,format=rgb24" \
    -frames:v 1 "$3"
}
# on_clear <width> <height> <pig width> <output>
on_clear() {
  ffmpeg -loglevel error -y -i "$pig" \
    -vf "$crop,scale=$3:-1:flags=lanczos,format=rgba,pad=$1:$2:(ow-iw)/2:(oh-ih)/2:color=0x00000000" \
    -frames:v 1 "$4"
}

for file in "$ios"/AppIcon.appiconset/*.png; do
  size=$(sips -g pixelWidth "$file" | awk '/pixelWidth/ {print $2}')
  on_green "$size" $((size * 84 / 100)) "$file"
done
on_clear 240 200 220 "$ios/LaunchImage.imageset/LaunchImage.png"
on_clear 480 400 440 "$ios/LaunchImage.imageset/LaunchImage@2x.png"
on_clear 720 600 660 "$ios/LaunchImage.imageset/LaunchImage@3x.png"

# Adaptive icons are 108 dp; launchers may cut all but the middle 66 dp.
for density in mdpi:2 hdpi:3 xhdpi:4 xxhdpi:6 xxxhdpi:8; do
  dir=$res/mipmap-${density%:*} n=${density#*:}
  on_green $((24 * n)) $((20 * n)) "$dir/ic_launcher.png"
  on_clear $((54 * n)) $((54 * n)) $((32 * n)) "$dir/ic_launcher_foreground.png"
done

mkdir -p build/store
on_green 512 430 build/store/play-icon-512.png
