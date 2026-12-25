import 'package:touchmark_gallery/styles/brutalist/brutalist.dart';
import 'package:touchmark_gallery/styles/brutalist/lot_screen.dart';
import 'package:touchmark_gallery/styles/brutalist/lots.dart';
import 'package:touchmark_gallery/styles/brutalist/wall_screen.dart';

import 'shots.dart';

void main() {
  final (light, dark) = (Brutalist.light(), Brutalist.dark());
  takeBoth(
    'brutalist-1',
    light: light,
    dark: dark,
    screen: () => LotScreen(lot: Lot.cruiser, onBuy: () {}),
  );
  takeBoth(
    'brutalist-2',
    light: light,
    dark: dark,
    screen: () => WallScreen(onOpen: (_) {}, onSell: () {}),
  );
}
