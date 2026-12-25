import 'package:touchmark_gallery/styles/luxury/compare_screen.dart';
import 'package:touchmark_gallery/styles/luxury/luxury.dart';
import 'package:touchmark_gallery/styles/luxury/treasure.dart';
import 'package:touchmark_gallery/styles/luxury/treasure_screen.dart';

import 'shots.dart';

void main() {
  final (light, dark) = (Luxury.light(), Luxury.dark());
  takeBoth(
    'luxury-1',
    light: light,
    dark: dark,
    screen: () => TreasureScreen(treasure: Treasure.watch, onKeep: () {}),
  );
  takeBoth(
    'luxury-2',
    light: light,
    dark: dark,
    screen: () => CompareScreen(
      left: Treasure.painted,
      right: Treasure.green,
      onSwap: () {},
    ),
  );
}
