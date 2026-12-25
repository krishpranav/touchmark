import 'package:material_ui/material_ui.dart';

import '../../look/look.dart';

/// Technical: the grey-green of a pocket calculator, near-black ink, and one
/// orange for what is happening now.
///
/// B612 was drawn for the displays of an aircraft cockpit: its digits are hard
/// to mistake for each other. Everything is exact. Charts have axes, columns
/// have heads, and every figure has its unit.
abstract final class Technical {
  static const lcd = (Color(0xFFC6D2B8), Color(0xFF10180F), Color(0xFF942400));
  static const steel = (
    Color(0xFFB9CBD6),
    Color(0xFF0B1720),
    Color(0xFF8C2100),
  );
  static const sand = (Color(0xFFE0CFA6), Color(0xFF1B1507), Color(0xFF8C2600));

  /// [panel] is the display, its ink, and the color of now.
  static Look light([(Color, Color, Color) panel = lcd]) => _look(
    Brightness.light,
    field: panel.$1,
    ink: panel.$2,
    signal: panel.$3,
    onSignal: panel.$1,
  );

  /// The same display with its light on.
  static Look dark([(Color, Color, Color) panel = lcd]) => _look(
    Brightness.dark,
    field: panel.$2,
    ink: panel.$1,
    signal: const Color(0xFFFF8A4C),
    onSignal: panel.$2,
  );

  static Look _look(
    Brightness brightness, {
    required Color field,
    required Color ink,
    required Color signal,
    required Color onSignal,
  }) => Look(
    brightness: brightness,
    field: field,
    ink: ink,
    soft: Color.lerp(field, ink, .72)!,
    line: Color.lerp(field, ink, .26)!,
    raised: Color.lerp(field, ink, .07)!,
    fill: ink,
    onFill: field,
    signal: signal,
    onSignal: onSignal,
    fault: signal,
    pairs: [
      for (final (display, ink, _) in [lcd, steel, sand])
        brightness == Brightness.light
            ? Pair(display, ink)
            : Pair(ink, display),
    ],
    figure: _type(112, 1, -5, isBold: true),
    headline: _type(34, 1.1, -.8, isBold: true),
    title: _type(17, 1.3, -.1, isBold: true),
    body: _type(16, 1.35, 0),
    label: _type(13, 1.35, 0),
    radius: 4,
    controlHeight: 54,
    margin: 18,
  );

  static TextStyle _type(
    double size,
    double height,
    double spacing, {
    bool isBold = false,
  }) => TextStyle(
    fontFamily: 'B612',
    fontWeight: isBold ? FontWeight.w700 : FontWeight.w400,
    fontSize: size,
    height: height,
    letterSpacing: spacing,
  );
}
