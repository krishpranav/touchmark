import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Split;
import 'package:touchmark_gallery/run/city_map.dart';
import 'package:touchmark_gallery/run/live_screen.dart';
import 'package:touchmark_gallery/run/run_data.dart';
import 'package:touchmark_gallery/run/summary_screen.dart';
import 'package:touchmark_gallery/styles/sporty/sporty.dart';
import 'package:touchmark_gallery/styles/style_app.dart';

import '../phone_view.dart';

Widget _dressed(Widget screen) =>
    Dressed(light: Sporty.light(), dark: Sporty.dark(), child: screen);

void main() {
  final map = CityMap.parse(
    File('assets/run/lakes_map.json').readAsStringSync(),
  );

  test('totals come from the splits', () {
    expect(sampleRun.metres, 6311);
    expect(sampleRun.time, const Duration(minutes: 32, seconds: 18));
    expect(clock(sampleRun.pace), '5:07');
  });

  test('the sample distance is the length of the drawn route', () {
    expect(map.routeMetres, closeTo(sampleRun.metres, 5));
  });

  test('a short last piece cannot be the fastest kilometre', () {
    const run = Run(
      title: 'Test',
      heartRate: 150,
      splits: [
        Split(metres: 1000, time: Duration(minutes: 5)),
        Split(metres: 100, time: Duration(seconds: 20)),
      ],
    );
    expect(run.fastest.metres, 1000);
  });

  test('pace is zero before the first step', () {
    expect(paceOf(0, const Duration(seconds: 4)), Duration.zero);
  });

  test('writes hours only when there are any', () {
    expect(clock(const Duration(minutes: 5, seconds: 9)), '5:09');
    expect(clock(const Duration(hours: 1, minutes: 2, seconds: 40)), '1:02:40');
  });

  test('the runner never leaves the route', () {
    expect(map.pointAt(-10), map.pointAt(0));
    expect(map.pointAt(1e6), map.pointAt(map.routeMetres));
  });

  testWidgets('counts while running, holds while paused, then finishes', (
    tester,
  ) async {
    var isFinished = false;
    await openOnPhone(
      tester,
      _dressed(LiveScreen(map: map, onFinish: () => isFinished = true)),
    );
    expect(find.text('Finish'), findsNothing);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('22:25'), findsOneWidget);
    await tester.tap(find.text('Pause'));
    await tester.pump(const Duration(seconds: 5));
    expect(find.text('22:25'), findsOneWidget);
    await tester.tap(find.text('Finish'));
    expect(isFinished, isTrue);
    await tester.tap(find.text('Resume'));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('22:26'), findsOneWidget);
  });

  testWidgets('saves a run once', (tester) async {
    await openOnPhone(
      tester,
      _dressed(SummaryScreen(map: map, run: sampleRun)),
    );
    expect(find.text('Fastest'), findsOneWidget);
    await tester.tap(find.text('Save run'));
    await tester.pump();
    expect(find.text('Saved'), findsOneWidget);
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );
  });
}
