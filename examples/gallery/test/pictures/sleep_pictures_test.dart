import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:touchmark_gallery/styles/atmospheric/atmospheric.dart';
import 'package:touchmark_gallery/sleep/evening_screen.dart';
import 'package:touchmark_gallery/sleep/morning_screen.dart';
import 'package:touchmark_gallery/sleep/night.dart';

import 'phone.dart';

void main() {
  testWidgets('morning', (tester) async {
    await takePicture(
      tester,
      'atmospheric-1',
      Theme(
        data: Atmospheric.light().theme,
        child: MorningScreen(
          nights: sampleNights,
          usual: sampleUsual,
          onSetAlarm: () {},
        ),
      ),
    );
  });

  testWidgets('evening', (tester) async {
    await takePicture(
      tester,
      'atmospheric-2',
      Theme(data: Atmospheric.dark().theme, child: const EveningScreen()),
    );
  });
}
