import 'package:material_ui/material_ui.dart';
import 'package:touchmark_flutter/preview.dart';
import 'package:touchmark_gallery/styles/atmospheric/atmospheric.dart';
import 'package:touchmark_gallery/sleep/evening_screen.dart';
import 'package:touchmark_gallery/sleep/sleep_app.dart';

import '../styles/style_preview.dart';

void main() {
  previewParts('atmospheric', (
    light: Atmospheric.light(),
    dark: Atmospheric.dark(),
  ));
  previewTest(
    'atmospheric-morning',
    app: (_) => const MaterialApp(home: SleepApp()),
    states: {PreviewState.full},
  );
  previewTest(
    'atmospheric-evening',
    app: (_) => MaterialApp(
      home: Theme(data: Atmospheric.dark().theme, child: const EveningScreen()),
    ),
    states: {PreviewState.full},
  );
}
