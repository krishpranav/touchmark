#!/bin/bash
# Makes the README's pictures from what Flutter renders. Needs ImageMagick and
# the WebP tools. Two are not made here, because they show the past: the bakery
# with and without the skill, and the macaw before it was turned around.
set -euo pipefail

cd "$(dirname "$0")/../examples/gallery"
flutter test test/pictures test/styles   # the screens
flutter test test/readme                 # the banners, which show the screens

pictures=build/pictures
images=../../docs/images
work=$(mktemp -d)
mkdir -p "$images/styles"

# The order of the banner. Neighbors differ as much as they can.
styles=(retro minimalist brutalist luxury playful swiss soft bold technical
  editorial sporty atmospheric)

# A little air around each tile, so rows and columns are equally far apart.
tile() {
  magick "$pictures/readme-tile-$1.png" \
    \( -size 840x600 xc:black -fill white \
    -draw "roundrectangle 0,0 839,599 28,28" \) \
    -alpha off -compose CopyOpacity -composite \
    -bordercolor none -compose Copy -border 6x12 "PNG32:$work/$1.png"
  cwebp -quiet -q 86 -alpha_q 95 "$work/$1.png" -o "$images/styles/$1.webp"
}

frames=()
for style in "${styles[@]}"; do
  tile "$style"
  frames+=(-lossy -q 80 -m 5 -d 1500 "$pictures/readme-banner-$style.png")
done
img2webp -loop 0 "${frames[@]}" -o "$images/hero.webp"
magick "$pictures/readme-banner-${styles[0]}.png" -quality 88 "$images/hero.jpg"

# Corners as round as a phone's, on nothing, for light pages and dark ones.
phone() {
  magick "$1" -resize 440x953! \
    \( -size 440x953 xc:black -fill white \
    -draw "roundrectangle 0,0 439,952 47,47" \) \
    -alpha off -compose CopyOpacity -composite "PNG32:$2"
}
phone "$pictures/default-parts.png" "$work/0.png"
phone "$pictures/swiss-parts-light.png" "$work/1.png"
phone "$pictures/soft-parts-light.png" "$work/2.png"
phone "$pictures/retro-parts-light.png" "$work/3.png"
montage "$work"/{0,1,2,3}.png -background none -tile 4x1 -geometry +20+0 \
  "PNG32:$work/form.png"
cwebp -quiet -q 86 -alpha_q 95 "$work/form.png" -o "$images/same-form.webp"

echo "Pictures are in docs/images. The working files are in $work."
