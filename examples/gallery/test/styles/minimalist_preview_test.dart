import 'package:touchmark_gallery/styles/minimalist/minimalist.dart';
import 'package:touchmark_gallery/styles/minimalist/shelf_screen.dart';
import 'package:touchmark_gallery/styles/minimalist/tea.dart';
import 'package:touchmark_gallery/styles/minimalist/timer_screen.dart';

import 'style_preview.dart';

void main() {
  final looks = (light: Minimalist.light(), dark: Minimalist.dark());
  previewStyle('minimalist-shelf', looks, ShelfScreen(onSteep: (_) {}));
  previewStyle(
    'minimalist-timer',
    looks,
    TimerScreen(tea: Tea.shelf.first, onStop: () {}),
  );
  previewParts('minimalist', looks);
}
