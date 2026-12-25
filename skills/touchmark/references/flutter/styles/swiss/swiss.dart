import 'package:material_ui/material_ui.dart';

import '../../look/look.dart';

typedef SwissColors = ({Color field, Color ink, Color raised, Color fault});

/// Swiss: one red field, white grotesque type, and a grid you can feel.
///
/// Everything starts on the left. Small facts stand in a narrow first column,
/// large ones run in the wide second. Photographs are printed in the field's own
/// color, so a mountain and the page are one piece.
abstract final class Swiss {
  /// One color and its ink. Nothing else is needed.
  static const red = (
    field: Color(0xFFC4121A),
    ink: Color(0xFFFFFFFF),
    raised: Color(0xFFA60D14),
    fault: Color(0xFFFFE45C),
  );
  static const yellow = (
    field: Color(0xFFFFD21F),
    ink: Color(0xFF0B0B0B),
    raised: Color(0xFFFFFFFF),
    fault: Color(0xFFA80C12),
  );
  static const blue = (
    field: Color(0xFF0F3BD6),
    ink: Color(0xFFFFFFFF),
    raised: Color(0xFF0B2FB0),
    fault: Color(0xFFFFE45C),
  );

  static Look light([SwissColors colors = red]) => _look(
    Brightness.light,
    field: colors.field,
    ink: colors.ink,
    raised: colors.raised,
    fault: colors.fault,
    fill: colors.ink,
    onFill: colors.ink == yellow.ink ? colors.field : colors.raised,
    signal: colors.ink,
    onSignal: colors.ink == yellow.ink ? colors.field : colors.raised,
  );

  static Look dark([SwissColors colors = red]) {
    final isPale = colors == yellow;
    final fill = colors == red ? const Color(0xFFE5232B) : colors.field;
    return _look(
      Brightness.dark,
      field: const Color(0xFF0B0B0B),
      ink: const Color(0xFFFFFFFF),
      raised: const Color(0xFF232323),
      fault: const Color(0xFFFF7A70),
      fill: fill,
      onFill: isPale ? colors.ink : const Color(0xFFFFFFFF),
      signal: fill,
      onSignal: isPale ? colors.ink : const Color(0xFFFFFFFF),
    );
  }

  static Look _look(
    Brightness brightness, {
    required Color field,
    required Color ink,
    required Color raised,
    required Color fault,
    required Color fill,
    required Color onFill,
    required Color signal,
    required Color onSignal,
  }) => Look(
    brightness: brightness,
    field: field,
    ink: ink,
    raised: raised,
    fault: fault,
    fill: fill,
    onFill: onFill,
    signal: signal,
    onSignal: onSignal,
    soft: Color.lerp(field, ink, .86)!,
    line: Color.lerp(field, ink, .5)!,
    figure: _type(150, .86, -8, FontWeight.w700),
    headline: _type(44, 1.02, -1.8, FontWeight.w700),
    title: _type(22, 1.2, -.4, FontWeight.w700),
    body: _type(18, 1.35, -.1),
    label: _type(15, 1.35, 0),
    radius: 0,
    stroke: 2,
    controlHeight: 60,
  );

  static TextStyle _type(
    double size,
    double height,
    double spacing, [
    FontWeight weight = FontWeight.w500,
  ]) => TextStyle(
    fontFamily: 'Archivo',
    fontWeight: weight,
    fontSize: size,
    height: height,
    letterSpacing: spacing,
  );
}
