import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:touchmark_flutter/preview.dart';

void main() {
  late Directory out;
  setUp(() => out = Directory.systemTemp.createTempSync('touchmark_compare'));
  tearDown(() => out.deleteSync(recursive: true));

  Widget screen(Color color) => WidgetsApp(
        color: color,
        builder: (_, __) => ColoredBox(color: color),
      );

  Future<void> render(WidgetTester tester, String name, Color color) =>
      renderPreview(
        tester,
        name: name,
        app: (_) => screen(color),
        states: {PreviewState.full},
        outDir: out.path,
      );

  Future<ui.Image> decode(String path) async {
    final codec = await ui.instantiateImageCodec(File(path).readAsBytesSync());
    return (await codec.getNextFrame()).image;
  }

  testWidgets('puts a screen before and after side by side', (tester) async {
    await render(tester, 'old', const Color(0xFFFFFFFF));
    await render(tester, 'new', const Color(0xFF0B0B0B));

    await tester.runAsync(
      () => compare('change', {'Before': 'old', 'After': 'new'},
          outDir: out.path),
    );

    final sheet = (await tester.runAsync(
      () => decode('${out.path}/change.png'),
    ))!;
    expect(sheet.width, greaterThan(2 * 393));
    expect(sheet.height, greaterThan(2 * 852), reason: 'light over dark');
  });

  testWidgets('says which screen was never rendered', (tester) async {
    await render(tester, 'old', const Color(0xFFFFFFFF));

    await tester.runAsync(
      () => expectLater(
        compare('change', {'Before': 'old', 'After': 'new'}, outDir: out.path),
        throwsA(
          isA<StateError>()
              .having((e) => e.message, 'message', contains('new/light.png')),
        ),
      ),
    );
  });

  test('a clean report asks for a judge, and never claims to be one', () {
    const report = PreviewReport(
      screen: 'home',
      conditions: ['light', 'dark'],
      findings: [],
    );

    expect(nextStep(report), contains('sheet.png'));
    expect(nextStep(report), contains('review.md'));
  });
}
