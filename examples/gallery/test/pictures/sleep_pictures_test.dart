import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:touchmark_gallery/sleep/daybreak.dart';
import 'package:touchmark_gallery/sleep/evening_screen.dart';
import 'package:touchmark_gallery/sleep/morning_screen.dart';
import 'package:touchmark_gallery/sleep/night.dart';

import 'phone.dart';

void main() {
  testWidgets('morning', (tester) async {
    await takePicture(
      tester,
      'sleep-1-morning',
      Theme(
        data: Daybreak.morning,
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
      'sleep-2-evening',
      Theme(data: Daybreak.evening, child: const EveningScreen()),
    );
  });
}
