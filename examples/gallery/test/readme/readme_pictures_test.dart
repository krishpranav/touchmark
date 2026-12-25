/// The pictures of the README. Run it after the other pictures were taken: the
/// banners show them. Then `docs/pictures.sh` puts them in place.
library;

import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:touchmark_gallery/look/look.dart';
import 'package:touchmark_gallery/styles/playful/playful.dart';

import '../fonts.dart';
import '../pictures/phone.dart' show loadImages;
import '../styles/all_styles.dart';
import 'style_banner.dart';
import 'style_tile.dart';

const _pixelRatio = 2.0;

/// The screen that says most about a style.
String _bestScreen(String style) => switch (style) {
  'atmospheric' => 'atmospheric-1',
  'playful' || 'brutalist' => '$style-2-light',
  _ => '$style-1-light',
};

void main() {
  for (final (style, light, _) in styles) {
    final screen = File('build/pictures/${_bestScreen(style)}.png');
    testWidgets('the banner of $style', (tester) async {
      // The spelling book is yellow, so its banner is too.
      final look = style == 'playful' ? Playful.light(1) : light;
      await _take(
        tester,
        'readme-banner-$style',
        look,
        StyleBanner.size,
        StyleBanner(style, screen: FileImage(screen)),
        file: FileImage(screen),
      );
    }, skip: !screen.existsSync());

    testWidgets('the tile of $style', (tester) async {
      await _take(
        tester,
        'readme-tile-$style',
        light,
        StyleTile.size,
        StyleTile(style),
        file: style == 'sporty' ? StyleTile.sneaker : null,
      );
    });
  }
}

Future<void> _take(
  WidgetTester tester,
  String name,
  Look look,
  Size size,
  Widget child, {
  FileImage? file,
}) async {
  await tester.runAsync(loadFonts);
  if (file != null) await tester.runAsync(() => _load(file));
  debugDisableShadows = false;
  debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
  tester.view
    ..devicePixelRatio = _pixelRatio
    ..physicalSize = size * _pixelRatio;
  addTearDown(tester.view.reset);
  try {
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: look.theme,
        home: child,
      ),
    );
    await loadImages(tester);
    await tester.pump(const Duration(milliseconds: 600));
    await tester.runAsync(() => _save(tester, name));
    await tester.pumpWidget(const SizedBox());
  } finally {
    debugDisableShadows = true;
    debugDefaultTargetPlatformOverride = null;
  }
}

/// Reads a picture from disk before a widget asks for it: once a widget has,
/// the test's clock holds the reading up for good.
Future<void> _load(FileImage file) {
  final isLoaded = Completer<void>();
  file
      .resolve(ImageConfiguration.empty)
      .addListener(
        ImageStreamListener(
          (_, _) => isLoaded.complete(),
          onError: isLoaded.completeError,
        ),
      );
  return isLoaded.future;
}

Future<void> _save(WidgetTester tester, String name) async {
  final view = tester.binding.renderViews.first;
  // ignore: invalid_use_of_protected_member
  final layer = view.debugLayer! as OffsetLayer;
  final image = await layer.toImage(view.paintBounds);
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  final file = File('build/pictures/$name.png');
  await file.create(recursive: true);
  await file.writeAsBytes(bytes!.buffer.asUint8List());
}
