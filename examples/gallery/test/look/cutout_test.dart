import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:touchmark_gallery/look/look.dart';
import 'package:touchmark_gallery/look/parts.dart';
import 'package:touchmark_gallery/styles/minimalist/minimalist.dart';

const _pole = Size(20, 300);
const _air = 60; // Field on both sides of the pole.

void main() {
  for (final (name, look) in [
    ('light', Minimalist.light()),
    ('dark', Minimalist.dark()),
  ]) {
    testWidgets('a standing thing has no shadow to cut at its foot, $name', (
      tester,
    ) async {
      final beside = await _besideThePole(tester, look, isStanding: true);

      expect(_distance(beside.foot, look.field), lessThan(4));
      expect(_distance(beside.middle, look.field), greaterThan(8));
    });
  }

  testWidgets('a thing in the open keeps its whole shadow', (tester) async {
    final look = Minimalist.light();
    final beside = await _besideThePole(tester, look, isStanding: false);

    expect(_distance(beside.foot, look.field), greaterThan(8));
  });
}

/// The colors just beside a dark pole, at half its height and at its foot.
Future<({Color middle, Color foot})> _besideThePole(
  WidgetTester tester,
  Look look, {
  required bool isStanding,
}) async {
  final boundary = GlobalKey();
  final image = (await tester.runAsync(_drawPole))!;
  await tester.pumpWidget(
    MaterialApp(
      theme: look.theme,
      home: Center(
        child: RepaintBoundary(
          key: boundary,
          child: ColoredBox(
            color: look.field,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: _air + .0),
              child: SizedBox.fromSize(
                size: _pole,
                child: Cutout(image, fall: 8, blur: 12, isStanding: isStanding),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.runAsync(
    () => precacheImage(image, tester.element(find.byType(Cutout))),
  );
  await tester.pumpAndSettle();

  final pixels = (await tester.runAsync(() async {
    final render =
        boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final picture = await render.toImage();
    return (await picture.toByteData(), picture.width);
  }))!;
  Color at(double y) {
    final byte = (y.toInt() * pixels.$2 + _air - 4) * 4;
    final data = pixels.$1!;
    return Color.fromARGB(
      255,
      data.getUint8(byte),
      data.getUint8(byte + 1),
      data.getUint8(byte + 2),
    );
  }

  return (middle: at(_pole.height / 2), foot: at(_pole.height - 1));
}

Future<ImageProvider> _drawPole() async {
  final recorder = ui.PictureRecorder();
  Canvas(recorder)
      .drawRect(Offset.zero & _pole, Paint()..color = const Color(0xFF333333));
  final image = await recorder.endRecording().toImage(
    _pole.width.toInt(),
    _pole.height.toInt(),
  );
  final png = await image.toByteData(format: ui.ImageByteFormat.png);
  return MemoryImage(png!.buffer.asUint8List());
}

/// How far apart two colors are, in steps of 255.
double _distance(Color a, Color b) =>
    [
      a.r - b.r,
      a.g - b.g,
      a.b - b.b,
    ].map((part) => part.abs()).reduce((x, y) => x > y ? x : y) *
    255;
