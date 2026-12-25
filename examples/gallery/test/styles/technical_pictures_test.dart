import 'package:touchmark_gallery/styles/technical/house_screen.dart';
import 'package:touchmark_gallery/styles/technical/price_screen.dart';
import 'package:touchmark_gallery/styles/technical/technical.dart';

import 'shots.dart';

void main() {
  final (light, dark) = (Technical.light(), Technical.dark());
  takeBoth(
    'technical-1',
    light: light,
    dark: dark,
    screen: () => PriceScreen(now: DateTime(2026, 5, 4, 9, 41), onPlan: (_) {}),
  );
  takeBoth('technical-2', light: light, dark: dark, screen: HouseScreen.new);
  takeLayouts('technical', light: Technical.light(), dark: Technical.dark());
}
