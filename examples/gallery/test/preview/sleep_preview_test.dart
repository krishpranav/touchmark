import 'package:material_ui/material_ui.dart';
import 'package:touchmark_flutter/preview.dart';
import 'package:touchmark_gallery/sleep/daybreak.dart';
import 'package:touchmark_gallery/sleep/evening_screen.dart';
import 'package:touchmark_gallery/sleep/sleep_app.dart';

void main() {
  previewTest(
    'sleep-morning',
    app: (_) => const MaterialApp(home: SleepApp()),
    states: {PreviewState.full},
  );
  previewTest(
    'sleep-evening',
    app: (_) => MaterialApp(
      home: Theme(data: Daybreak.evening, child: const EveningScreen()),
    ),
    states: {PreviewState.full},
  );
}
