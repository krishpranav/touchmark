import 'package:touchmark_gallery/styles/luxury/compare_screen.dart';
import 'package:touchmark_gallery/styles/luxury/treasure.dart';
import 'package:touchmark_gallery/styles/luxury/treasure_screen.dart';
import 'package:touchmark_gallery/styles/luxury/luxury.dart';

import 'style_preview.dart';

void main() {
  final looks = (light: Luxury.light(), dark: Luxury.dark());
  previewStyle(
    'luxury-watch',
    looks,
    TreasureScreen(treasure: Treasure.watch, onKeep: () {}),
  );
  previewStyle(
    'luxury-compare',
    looks,
    CompareScreen(left: Treasure.painted, right: Treasure.green, onSwap: () {}),
  );
  previewParts('luxury', looks);
}
