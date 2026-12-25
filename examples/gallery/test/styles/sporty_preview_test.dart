import 'dart:io';

import 'package:touchmark_gallery/run/city_map.dart';
import 'package:touchmark_gallery/run/live_screen.dart';
import 'package:touchmark_gallery/run/run_data.dart';
import 'package:touchmark_gallery/run/summary_screen.dart';
import 'package:touchmark_gallery/styles/sporty/sporty.dart';

import 'style_preview.dart';

void main() {
  final looks = (light: Sporty.light(), dark: Sporty.dark());
  final map = CityMap.parse(
    File('assets/run/lakes_map.json').readAsStringSync(),
  );
  previewStyle('sporty-live', looks, LiveScreen(map: map, onFinish: () {}));
  previewStyle(
    'sporty-summary',
    looks,
    SummaryScreen(map: map, run: sampleRun),
  );
  previewParts('sporty', looks);
}
