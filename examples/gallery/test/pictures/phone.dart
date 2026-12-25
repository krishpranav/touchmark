/// Takes a picture of a screen as it looks on an iPhone, three pixels to the
/// point, with the system's own bars drawn on.
library;

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../fonts.dart';

const _screen = Size(393, 852);
const _pixelRatio = 3.0;
const _insets = FakeViewPadding(
  top: 59 * _pixelRatio,
  bottom: 34 * _pixelRatio,
);

Future<void> takePicture(
  WidgetTester tester,
  String name,
  Widget screen, {
  Future<void> Function(WidgetTester tester)? before,
  Brightness brightness = Brightness.light,
}) async {
  await tester.runAsync(loadFonts);
  debugDisableShadows = false;
  debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
  tester.view
    ..devicePixelRatio = _pixelRatio
    ..physicalSize = _screen * _pixelRatio
    ..padding = _insets
    ..viewPadding = _insets;
  tester.platformDispatcher
    ..platformBrightnessTestValue = brightness
    ..alwaysUse24HourFormatTestValue = true;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  try {
    await tester.pumpWidget(
      MaterialApp(debugShowCheckedModeBanner: false, home: screen),
    );
    await tester.pump();
    await loadImages(tester);
    await tester.pump(const Duration(milliseconds: 600));
    await before?.call(tester);
    await loadImages(tester);
    await tester.pump(const Duration(milliseconds: 600));
    await tester.runAsync(() => _save(tester, name));
    await tester.pumpWidget(const SizedBox());
  } finally {
    debugDisableShadows = true;
    debugDefaultTargetPlatformOverride = null;
  }
}

Future<void> loadImages(WidgetTester tester) => tester.runAsync(() async {
  final images = find.byType(Image, skipOffstage: false).evaluate().toList();
  for (final element in images) {
    await precacheImage((element.widget as Image).image, element);
  }
});

Future<void> _save(WidgetTester tester, String name) async {
  final view = tester.binding.renderViews.first;
  // ignore: invalid_use_of_protected_member
  final layer = view.debugLayer! as OffsetLayer;
  final screen = await layer.toImage(view.paintBounds);
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)
    ..drawImage(screen, Offset.zero, Paint())
    ..scale(_pixelRatio);
  _drawBars(canvas, isDarkBelow: await _isDarkAtHomeIndicator(screen));
  final size = _screen * _pixelRatio;
  final image = await recorder.endRecording().toImage(
    size.width.round(),
    size.height.round(),
  );
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  // Whole or not at all: the README's banners read it from another test.
  final draft = File('build/pictures/$name.png.part');
  await draft.create(recursive: true);
  await draft.writeAsBytes(bytes!.buffer.asUint8List());
  await draft.rename('build/pictures/$name.png');
}

/// iOS colors the home indicator by what lies under it, not by what an app asks.
Future<bool> _isDarkAtHomeIndicator(ui.Image screen) async {
  final bytes = (await screen.toByteData())!;
  final y = screen.height - (10 * _pixelRatio).round();
  var light = 0.0;
  for (var x = 0; x < screen.width; x++) {
    final at = (y * screen.width + x) * 4;
    light += Color.fromARGB(
      255,
      bytes.getUint8(at),
      bytes.getUint8(at + 1),
      bytes.getUint8(at + 2),
    ).computeLuminance();
  }
  return light / screen.width < .3;
}

void _drawBars(Canvas canvas, {required bool isDarkBelow}) {
  final style = SystemChrome.latestStyle;
  final ink = style?.statusBarBrightness == Brightness.dark
      ? Colors.white
      : Colors.black;
  final fill = Paint()..color = ink;
  RRect box(double x, double y, double w, double h, double r) =>
      RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(r));

  canvas.drawRRect(
    box(133.5, 11, 126, 37, 18.5),
    Paint()..color = Colors.black,
  );
  final clock = TextPainter(
    textDirection: TextDirection.ltr,
    text: TextSpan(
      text: '9:41',
      style: TextStyle(
        fontFamily: 'SystemUi',
        fontVariations: const [FontVariation.weight(620)],
        fontSize: 17,
        color: ink,
      ),
    ),
  )..layout();
  clock.paint(canvas, Offset(66 - clock.width / 2, 30 - clock.height / 2));
  for (var i = 0; i < 4; i++) {
    final height = 4.0 + i * 2.6;
    canvas.drawRRect(box(290 + i * 4.9, 36 - height, 3.2, height, 1), fill);
  }
  final arc = Paint()
    ..color = ink
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2.5;
  const base = Offset(324, 35.4);
  for (final radius in const [10.4, 6.4]) {
    canvas.drawArc(
      Rect.fromCircle(center: base, radius: radius),
      -2.36,
      1.58,
      false,
      arc,
    );
  }
  canvas
    ..drawArc(
      Rect.fromCircle(center: base, radius: 3.6),
      -2.36,
      1.58,
      true,
      fill,
    )
    ..drawRRect(
      box(340.5, 24, 24, 12, 3.8),
      Paint()
        ..color = ink.withValues(alpha: .4)
        ..style = PaintingStyle.stroke,
    )
    ..drawRRect(box(342.5, 26, 20, 8, 2.2), fill)
    ..drawRRect(
      box(366, 28, 1.6, 4, .8),
      Paint()..color = ink.withValues(alpha: .45),
    );
  final home = isDarkBelow ? Colors.white : Colors.black;
  canvas.drawRRect(
    box(_screen.width / 2 - 69.5, _screen.height - 13, 139, 5, 2.5),
    Paint()..color = home,
  );
}
