import 'package:touchmark_gallery/styles/retro/diner_screen.dart';
import 'package:touchmark_gallery/styles/retro/drink_screen.dart';
import 'package:touchmark_gallery/styles/retro/retro.dart';

import 'style_preview.dart';

void main() {
  final looks = (light: Retro.light(), dark: Retro.dark());
  previewStyle('retro-diner', looks, DinerScreen(onOrder: (_) {}));
  previewStyle('retro-drink', looks, DrinkScreen(onAdd: (_) {}));
  previewParts('retro', looks);
}
