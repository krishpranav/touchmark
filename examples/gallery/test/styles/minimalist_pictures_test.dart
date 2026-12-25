import 'package:touchmark_gallery/styles/minimalist/minimalist.dart';
import 'package:touchmark_gallery/styles/minimalist/shelf_screen.dart';
import 'package:touchmark_gallery/styles/minimalist/tea.dart';
import 'package:touchmark_gallery/styles/minimalist/timer_screen.dart';

import 'shots.dart';

void main() {
  final (light, dark) = (Minimalist.light(), Minimalist.dark());
  takeBoth(
    'minimalist-1',
    light: light,
    dark: dark,
    screen: () => ShelfScreen(onSteep: (_) {}),
  );
  takeBoth(
    'minimalist-2',
    light: light,
    dark: dark,
    screen: () => TimerScreen(
      tea: Tea.shelf.first,
      elapsed: const Duration(seconds: 19),
      onStop: () {},
    ),
  );
  takeLayouts('minimalist', light: Minimalist.light(), dark: Minimalist.dark());
}
