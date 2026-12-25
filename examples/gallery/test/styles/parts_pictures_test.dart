import 'package:touchmark_gallery/styles/editorial/editorial.dart';
import 'package:touchmark_gallery/styles/minimalist/minimalist.dart';
import 'package:touchmark_gallery/styles/parts_screen.dart';
import 'package:touchmark_gallery/styles/playful/playful.dart';
import 'package:touchmark_gallery/styles/technical/technical.dart';

import 'shots.dart';

void main() {
  for (final (name, light, dark) in [
    ('minimalist', Minimalist.light(), Minimalist.dark()),
    ('editorial', Editorial.light(), Editorial.dark()),
    ('technical', Technical.light(), Technical.dark()),
    ('playful', Playful.light(3), Playful.dark(3)),
  ]) {
    takeBoth('$name-parts', light: light, dark: dark, screen: PartsScreen.new);
    takeBoth(
      '$name-trouble',
      light: light,
      dark: dark,
      screen: () => const TroubleScreen(isMenuOpen: true),
    );
  }
}
