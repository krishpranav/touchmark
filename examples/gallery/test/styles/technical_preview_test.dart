import 'package:touchmark_gallery/styles/technical/house_screen.dart';
import 'package:touchmark_gallery/styles/technical/price_screen.dart';
import 'package:touchmark_gallery/styles/technical/technical.dart';

import 'style_preview.dart';

void main() {
  final looks = (light: Technical.light(), dark: Technical.dark());
  previewStyle(
    'technical-prices',
    looks,
    PriceScreen(now: DateTime(2026, 5, 4, 9, 41), onPlan: (_) {}),
  );
  previewStyle('technical-house', looks, const HouseScreen());
  previewParts('technical', looks);
}
