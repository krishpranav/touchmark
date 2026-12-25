import 'package:touchmark_gallery/styles/retro/retro.dart';
import 'package:touchmark_gallery/styles/retro/diner_screen.dart';
import 'package:touchmark_gallery/styles/retro/drink_screen.dart';

import 'shots.dart';

void main() {
  final (light, dark) = (Retro.light(), Retro.dark());
  takeBoth(
    'retro-1',
    light: light,
    dark: dark,
    screen: () => DinerScreen(onOrder: (_) {}),
  );
  takeBoth(
    'retro-2',
    light: light,
    dark: dark,
    screen: () => DrinkScreen(onAdd: (_) {}),
  );
}
