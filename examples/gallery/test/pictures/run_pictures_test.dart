import 'dart:io';

import 'package:touchmark_gallery/run/city_map.dart';
import 'package:touchmark_gallery/run/live_screen.dart';
import 'package:touchmark_gallery/run/run_data.dart';
import 'package:touchmark_gallery/run/summary_screen.dart';
import 'package:touchmark_gallery/styles/sporty/sporty.dart';

import '../styles/shots.dart';

void main() {
  final (light, dark) = (Sporty.light(), Sporty.dark());
  final map = CityMap.parse(
    File('assets/run/lakes_map.json').readAsStringSync(),
  );
  takeBoth(
    'sporty-1',
    light: light,
    dark: dark,
    screen: () => LiveScreen(map: map, onFinish: () {}),
  );
  takeBoth(
    'sporty-2',
    light: light,
    dark: dark,
    screen: () => SummaryScreen(map: map, run: sampleRun),
  );
}
