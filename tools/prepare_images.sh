#!/bin/bash
# Convert the supplied 3x PNG artwork to lossless WebP for the app.
# Needs cwebp (brew install webp). Outputs are committed, so CI does not run this.
set -euo pipefail
cd "$(dirname "$0")/.."
src=handoff/assets
# Phase 2 replaced the golden pig and origami artwork.
src2=handoff-phase2/assets
look_src() { # look: the folder holding its artwork
  case $1 in gold | origami) echo $src2/png/characters/$1 ;; *) echo $src/png/characters/$1 ;; esac
}

convert() { # source png, output name, extra cwebp options
  cwebp -quiet -lossless -z 9 -m 6 -metadata none "${@:3}" "$1" -o "$2"
}

out=assets/images
convert $src/png/chart/cloud_base.png $out/cloud_base.webp
convert $src/png/chart/cloud_face.png $out/cloud_face.webp
convert $src/png/scenery/cloud_bank_1.png $out/cloud_bank_1.webp
convert $src/png/scenery/cloud_bank_2.png $out/cloud_bank_2.webp
convert $src/png/scenery/cloud_puff_1.png $out/cloud_puff_1.webp
convert $src/png/scenery/cloud_puff_2.png $out/cloud_puff_2.webp
convert $src/png/ui/reticle.png $out/reticle.webp
convert $src/png/ui/tap_hand.png $out/tap_hand.webp
# Parts of every look, put together by lib/game/pig_painter.dart.
for look in baby fluffy pilot butterfly origami gold; do
  for part in back wing front_happy front_oops; do
    convert "$(look_src $look)/$part.png" $out/${look}_$part.webp
  done
done
convert $src/brand/erex_mark.png $out/erex_mark.webp -resize 204 0
convert $src/brand/erex_logo.png web/loading/erex_logo.webp -resize 510 0
convert $src/png/scenery/hills_and_shop.png $out/hills_and_shop.webp
convert $src/brand/erex_logo.png $out/erex_logo.webp -resize 416 0
convert $src/png/ui/life_full.png $out/life_full.webp
convert $src/png/ui/life_empty.png $out/life_empty.webp
convert $src/png/food/tonkatsu.png $out/food_tonkatsu.webp
convert $src/png/food/curry.png $out/food_curry.webp
# Small pictures for the stage and outfit cards: 140 units wide at 3x.
for look in baby fluffy pilot butterfly origami gold; do
  convert "$(look_src $look)/full_front.png" $out/${look}_card.webp -resize 420 0
done
# Obstacles and the skies of stages 2 to 4.
for name in bird bird_bumped bird_helmet gust leaf star warning; do
  convert $src/png/obstacles/$name.png $out/$name.webp
done
convert $src/png/scenery/moon.png $out/moon.webp
convert $src/png/scenery/planet.png $out/planet.webp
# Phase 2 artwork: steering and fall arrows, flap lines, sun, star fields and
# confetti.
for name in steer_arrow_white steer_arrow_green steer_arrow_yellow fall_arrow; do
  convert $src2/png/ui/$name.png $out/$name.webp
done
for name in flap_lines confetti confetti_piece_1 confetti_piece_2 confetti_piece_3 confetti_piece_4 confetti_piece_5; do
  convert $src2/png/effects/$name.png $out/$name.webp
done
for name in sun stars_night stars_space stars_cut_guide; do
  convert $src2/png/scenery/$name.png $out/$name.webp
done
