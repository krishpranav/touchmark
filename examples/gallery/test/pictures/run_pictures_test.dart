import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:touchmark_gallery/run/city_map.dart';
import 'package:touchmark_gallery/run/homestretch.dart';
import 'package:touchmark_gallery/run/live_screen.dart';
import 'package:touchmark_gallery/run/run_data.dart';
import 'package:touchmark_gallery/run/summary_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'phone.dart';

void main() {
  final map = CityMap.parse(
    File('assets/run/lakes_map.json').readAsStringSync(),
  );

  testWidgets('live run', (tester) async {
    await takePicture(
      tester,
      'run-1-live',
      Theme(
        data: Homestretch.theme,
        child: LiveScreen(map: map, onFinish: () {}),
      ),
    );
  });

  testWidgets('summary', (tester) async {
    await takePicture(
      tester,
      'run-2-summary',
      Theme(
        data: Homestretch.theme,
        child: SummaryScreen(map: map, run: sampleRun),
      ),
    );
  });
}
