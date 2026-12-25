#!/bin/bash
# Copies the code the skill hands out from the gallery, where it is tested.
set -euo pipefail
cd "$(dirname "$0")"
to=../../skills/touchmark/references/flutter
mkdir -p "$to/look" "$to/openings"
styles="minimalist editorial swiss luxury soft playful brutalist retro technical
  atmospheric bold sporty"
for style in $styles; do
  mkdir -p "$to/styles/$style"
  cp "lib/styles/$style/$style.dart" "$to/styles/$style/"
done
cp lib/styles/editorial/drop_cap.dart "$to/styles/editorial/"
cp lib/styles/playful/sticker.dart "$to/styles/playful/"
cp lib/styles/swiss/duotone.dart "$to/styles/swiss/"
cp lib/styles/brutalist/slab.dart "$to/styles/brutalist/"
cp lib/look/*.dart "$to/look/"
for file in lib/openings/*.dart; do
  [[ $file == */dress.dart ]] || cp "$file" "$to/openings/"
done
