import 'package:touchmark_gallery/styles/playful/book_screen.dart';
import 'package:touchmark_gallery/styles/playful/playful.dart';
import 'package:touchmark_gallery/styles/playful/spell_screen.dart';
import 'package:touchmark_gallery/styles/playful/words.dart';

import 'style_preview.dart';

void main() {
  final looks = (light: Playful.light(), dark: Playful.dark());
  previewStyle(
    'playful-spell',
    looks,
    SpellScreen(word: Word.cake, onSay: () {}, onSolved: () {}),
  );
  previewStyle('playful-book', (
    light: Playful.light(1),
    dark: Playful.dark(1),
  ), BookScreen(onNext: () {}));
  previewParts('playful', looks);
}
