#!/bin/bash
# Copies the code the skill hands out from the gallery, where it is tested.
set -euo pipefail
cd "$(dirname "$0")"
to=../../skills/touchmark/references/flutter
mkdir -p "$to/look" "$to/openings"
for style in minimalist editorial technical playful; do
  mkdir -p "$to/styles/$style"
  cp "lib/styles/$style/$style.dart" "$to/styles/$style/"
done
cp lib/styles/editorial/drop_cap.dart "$to/styles/editorial/"
cp lib/styles/playful/sticker.dart "$to/styles/playful/"
cp lib/look/*.dart "$to/look/"
for file in lib/openings/*.dart; do
  [[ $file == */dress.dart ]] || cp "$file" "$to/openings/"
done
