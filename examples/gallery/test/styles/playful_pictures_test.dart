import 'package:touchmark_gallery/styles/playful/book_screen.dart';
import 'package:touchmark_gallery/styles/playful/playful.dart';
import 'package:touchmark_gallery/styles/playful/spell_screen.dart';
import 'package:touchmark_gallery/styles/playful/words.dart';

import 'shots.dart';

void main() {
  takeBoth(
    'playful-1',
    light: Playful.light(),
    dark: Playful.dark(),
    screen: () => SpellScreen(word: Word.cake, onSay: () {}, onSolved: () {}),
  );
  takeBoth(
    'playful-2',
    light: Playful.light(1),
    dark: Playful.dark(1),
    screen: () => BookScreen(onNext: () {}),
  );
  takeLayouts('playful', light: Playful.light(), dark: Playful.dark());
}
