import 'package:touchmark_gallery/styles/brutalist/lot_screen.dart';
import 'package:touchmark_gallery/styles/brutalist/lots.dart';
import 'package:touchmark_gallery/styles/brutalist/wall_screen.dart';
import 'package:touchmark_gallery/styles/brutalist/brutalist.dart';

import 'style_preview.dart';

void main() {
  final looks = (light: Brutalist.light(), dark: Brutalist.dark());
  previewStyle(
    'brutalist-lot',
    looks,
    LotScreen(lot: Lot.cruiser, onBuy: () {}),
  );
  previewStyle(
    'brutalist-wall',
    looks,
    WallScreen(onOpen: (_) {}, onSell: () {}),
  );
  previewParts('brutalist', looks);
}
