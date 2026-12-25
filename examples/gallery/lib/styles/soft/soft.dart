import 'package:material_ui/material_ui.dart';

import '../../look/look.dart';

typedef SoftColors = ({Color field, Color ink, Color raised, Color fault});

/// Soft: a warm field, round letters and one large rounded sheet.
///
/// Soft is not pale: the field has a real color and the ink is nearly black.
/// Nothing glows, floats or looks pressed in. The animal does the charming.
abstract final class Soft {
  /// A warm field, its deepest shade, and the pale sheet that lies on it.
  static const apricot = (
    field: Color(0xFFFFCBB0),
    ink: Color(0xFF4A1B35),
    raised: Color(0xFFFFF2EA),
    fault: Color(0xFFA01030),
  );
  static const butter = (
    field: Color(0xFFFFE08F),
    ink: Color(0xFF43300A),
    raised: Color(0xFFFFF8E3),
    fault: Color(0xFFA3150F),
  );
  static const sky = (
    field: Color(0xFFBCDCF8),
    ink: Color(0xFF1A2D57),
    raised: Color(0xFFEEF7FF),
    fault: Color(0xFFA3102A),
  );

  static Look light([SoftColors colors = apricot]) => _look(
    Brightness.light,
    field: colors.field,
    ink: colors.ink,
    raised: colors.raised,
    fault: colors.fault,
    fill: colors.ink,
    onFill: colors.raised,
    signal: colors.ink,
    onSignal: colors.raised,
  );

  static Look dark([SoftColors colors = apricot]) {
    final field = Color.lerp(colors.ink, const Color(0xFF000000), .4)!;
    return _look(
      Brightness.dark,
      field: field,
      ink: colors.raised,
      raised: Color.lerp(field, colors.field, .16)!,
      fault: const Color(0xFFFF9D97),
      fill: colors.field,
      onFill: colors.ink,
      signal: colors.field,
      onSignal: colors.ink,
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
    soft: Color.lerp(field, ink, .78)!,
    line: Color.lerp(field, ink, .18)!,
    figure: _type(120, 1, -4, FontWeight.w700),
    headline: _type(38, 1.14, -.8, FontWeight.w700),
    title: _type(21, 1.25, -.2, FontWeight.w700),
    body: _type(18, 1.4, 0),
    label: _type(15, 1.35, 0),
    radius: 30,
    stroke: 1.5,
    controlHeight: 62,
    margin: 16,
  );

  static TextStyle _type(
    double size,
    double height,
    double spacing, [
    FontWeight weight = FontWeight.w500,
  ]) => TextStyle(
    fontFamily: 'ZenMaruGothic',
    fontWeight: weight,
    fontSize: size,
    height: height,
    letterSpacing: spacing,
  );
}
