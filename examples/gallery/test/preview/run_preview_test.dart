import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:touchmark_flutter/preview.dart';
import 'package:touchmark_gallery/run/city_map.dart';
import 'package:touchmark_gallery/run/homestretch.dart';
import 'package:touchmark_gallery/run/live_screen.dart';
import 'package:touchmark_gallery/run/run_data.dart';
import 'package:touchmark_gallery/run/summary_screen.dart';

void main() {
  final map = CityMap.parse(
    File('assets/run/lakes_map.json').readAsStringSync(),
  );
  Widget inHomestretch(Widget screen) => MaterialApp(
    home: Theme(data: Homestretch.theme, child: screen),
  );

  previewTest(
    'run-live',
    app: (_) => inHomestretch(LiveScreen(map: map, onFinish: () {})),
    states: {PreviewState.full},
  );
  previewTest(
    'run-summary',
    app: (_) => inHomestretch(SummaryScreen(map: map, run: sampleRun)),
    states: {PreviewState.full},
  );
}
