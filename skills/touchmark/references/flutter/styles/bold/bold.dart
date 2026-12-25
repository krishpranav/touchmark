import 'package:material_ui/material_ui.dart';

import '../../look/look.dart';

typedef BoldColors = ({Color field, Color ink, Color raised, Color fault});

/// Bold: one bright field, dark ink, and things as large as they are good.
///
/// The things bring every other color, so the interface brings none.
abstract final class Bold {
  /// A bright field and an ink that is nearly black.
  static const yolk = (
    field: Color(0xFFFFC52E),
    ink: Color(0xFF1E1206),
    raised: Color(0xFFFFFFFF),
    fault: Color(0xFFA00F08),
  );
  static const leaf = (
    field: Color(0xFFA6DE6E),
    ink: Color(0xFF10240A),
    raised: Color(0xFFFFFFFF),
    fault: Color(0xFF9A0E10),
  );
  static const sky = (
    field: Color(0xFF86D3FF),
    ink: Color(0xFF06223A),
    raised: Color(0xFFFFFFFF),
    fault: Color(0xFFA00C1E),
  );

  static Look light([BoldColors colors = yolk]) => _look(
    Brightness.light,
    field: colors.field,
    ink: colors.ink,
    raised: colors.raised,
    fault: colors.fault,
    fill: colors.ink,
    onFill: colors.field,
    signal: colors.ink,
    onSignal: colors.field,
  );

  static Look dark([BoldColors colors = yolk]) => _look(
    Brightness.dark,
    field: colors.ink,
    ink: colors.field,
    raised: Color.lerp(colors.ink, colors.field, .13)!,
    fault: const Color(0xFFFF8F78),
    fill: colors.field,
    onFill: colors.ink,
    signal: colors.field,
    onSignal: colors.ink,
  );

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
    line: Color.lerp(field, ink, .2)!,
    figure: _type(130, 1.02, -6, FontWeight.w800),
    headline: _type(32, 1.02, -.8, FontWeight.w800),
    title: _type(19, 1.2, -.2, FontWeight.w800),
    body: _type(16, 1.38, 0),
    label: _type(14.5, 1.35, 0),
    controlHeight: 58,
  );

  static TextStyle _type(
    double size,
    double height,
    double spacing, [
    FontWeight weight = FontWeight.w500,
  ]) => TextStyle(
    fontFamily: 'Parkinsans',
    fontWeight: weight,
    fontSize: size,
    height: height,
    letterSpacing: spacing,
  );
}
