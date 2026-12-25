import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:touchmark_gallery/look/look.dart';
import 'package:touchmark_gallery/styles/parts_screen.dart';

import 'phone.dart';

/// The form every style dresses, in the theme Flutter starts with. The README
/// shows it next to the four styles.
void main() {
  final roboto = File(
    '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts/Roboto-Regular.ttf',
  );

  testWidgets('the form without a style', (tester) async {
    await tester.runAsync(() async {
      final loader = FontLoader('Roboto')
        ..addFont(roboto.readAsBytes().then(ByteData.sublistView));
      await loader.load();
    });
    final base = ThemeData(fontFamily: 'Roboto');
    await takePicture(
      tester,
      'default-parts',
      Theme(
        data: base.copyWith(extensions: [_asFlutterHasIt(base)]),
        child: const PartsScreen(),
      ),
    );
  });
}

/// Material's own colors, sizes and margins, for the few things the form asks
/// a look for.
Look _asFlutterHasIt(ThemeData base) {
  final (colors, text) = (base.colorScheme, base.textTheme);
  return Look(
    brightness: Brightness.light,
    field: colors.surface,
    ink: colors.onSurface,
    soft: colors.onSurfaceVariant,
    line: colors.outlineVariant,
    raised: colors.surfaceContainer,
    fill: colors.primary,
    onFill: colors.onPrimary,
    signal: colors.primary,
    onSignal: colors.onPrimary,
    fault: colors.error,
    figure: text.displayLarge!,
    headline: text.headlineLarge!,
    title: text.titleLarge!,
    body: text.bodyLarge!,
    label: text.bodySmall!,
    controlHeight: 40,
    margin: 16,
  );
}
