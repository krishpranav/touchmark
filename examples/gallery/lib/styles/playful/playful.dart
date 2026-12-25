import 'package:material_ui/material_ui.dart';

import '../../look/look.dart';

/// Playful: photographs turned into stickers, one bright field to a screen,
/// and soft fat letters.
///
/// Things have a white edge, as if punched out of a sheet, and lie a little
/// askew. Controls are large, round and flat: no shine and no thick bottom
/// edge to make them look like toys.
abstract final class Playful {
  static const _navy = Color(0xFF14123D);

  /// The fields a screen can have. Navy reads on every one of them.
  static const fields = [
    Color(0xFF45B8FF), // sky
    Color(0xFFFFD02E), // sun
    Color(0xFFFF8E7F), // coral
    Color(0xFF43D693), // grass
    Color(0xFFBFA2FF), // lilac
  ];

  static Look light([int field = 0]) => _look(
    Brightness.light,
    field: fields[field % fields.length],
    ink: _navy,
    raised: const Color(0xFFFFFFFF),
    fill: _navy,
    onFill: const Color(0xFFFFFFFF),
  );

  /// Bedtime: navy all over, and the colors move to the letters and the button.
  static Look dark([int field = 0]) => _look(
    Brightness.dark,
    field: _navy,
    ink: const Color(0xFFFFFFFF),
    raised: const Color(0xFF2A2766),
    fill: fields[field % fields.length],
    onFill: _navy,
  );

  static Look _look(
    Brightness brightness, {
    required Color field,
    required Color ink,
    required Color raised,
    required Color fill,
    required Color onFill,
  }) => Look(
    brightness: brightness,
    field: field,
    ink: ink,
    soft: Color.lerp(field, ink, .8)!,
    line: Color.lerp(field, ink, .2)!,
    raised: raised,
    fill: fill,
    onFill: onFill,
    signal: const Color(0xFFFFFFFF),
    onSignal: _navy,
    fault: brightness == Brightness.light
        ? const Color(0xFF7A0F1F)
        : const Color(0xFFFFA69B),
    // Without the color the screen or its button has already.
    pairs: [
      for (final color in fields)
        if (color != field && color != fill) Pair(color, _navy),
    ],
    figure: _type(84, 1, 0, 800),
    headline: _type(40, 1.05, 0, 800),
    title: _type(22, 1.2, 0, 800),
    body: _type(20, 1.35, 0, 600),
    label: _type(17, 1.3, 0, 600),
    radius: 26,
    stroke: 3,
    controlHeight: 68,
  );

  static TextStyle _type(
    double size,
    double height,
    double spacing,
    int weight,
  ) => TextStyle(
    fontFamily: 'SourGummy',
    fontWeight: weight == 800 ? FontWeight.w800 : FontWeight.w600,
    fontSize: size,
    height: height,
    letterSpacing: spacing,
  );
}
