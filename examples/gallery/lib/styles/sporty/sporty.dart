import 'package:material_ui/material_ui.dart';

import '../../look/look.dart';

typedef SportyColors = ({Color field, Color ink, Color raised, Color fault});

/// Sporty: loud color and figures as tall as the phone allows.
///
/// It is read at arm's length and out of breath, so there are no icons, no
/// boxes and no thin type.
abstract final class Sporty {
  /// A loud field and its darkest shade.
  static const pink = (
    field: Color(0xFFFF7DAF),
    ink: Color(0xFF45081F),
    raised: Color(0xFFFFA6C9),
    fault: Color(0xFF7A0014),
  );
  static const ice = (
    field: Color(0xFF7FE0FF),
    ink: Color(0xFF06263C),
    raised: Color(0xFFB5EDFF),
    fault: Color(0xFF8C0F20),
  );
  static const lilac = (
    field: Color(0xFFB7A4FF),
    ink: Color(0xFF1C0E4C),
    raised: Color(0xFFD5C9FF),
    fault: Color(0xFF7D0A22),
  );

  static Look light([SportyColors colors = pink]) => _look(
    Brightness.light,
    field: colors.field,
    ink: colors.ink,
    raised: colors.raised,
    fault: colors.fault,
    fill: colors.ink,
    onFill: const Color(0xFFFFFFFF),
    signal: const Color(0xFFFFFFFF),
    onSignal: colors.ink,
  );

  /// When it is over: the two change places.
  static Look dark([SportyColors colors = pink]) => _look(
    Brightness.dark,
    field: colors.ink,
    ink: Color.lerp(colors.field, const Color(0xFFFFFFFF), .16)!,
    raised: Color.lerp(colors.ink, colors.field, .08)!,
    fault: const Color(0xFFFFC9A6),
    fill: colors.field,
    onFill: colors.ink,
    signal: const Color(0xFFFFFFFF),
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
    soft: Color.lerp(field, ink, brightness == Brightness.light ? .92 : .84)!,
    line: Color.lerp(field, ink, .26)!,
    figure: figure(220).copyWith(height: .8),
    headline: figure(60).copyWith(height: .8),
    title: _words(21, 1.2, FontWeight.w700),
    body: _words(17, 1.25, FontWeight.w700),
    label: _words(15, 1.3, FontWeight.w500),
    radius: 18,
    controlHeight: 68,
  );

  /// Figures sit on their own height: no spare line around them.
  static TextStyle figure(double size) => TextStyle(
    fontFamily: 'SofiaSansExtraCondensed',
    fontWeight: FontWeight.w900,
    fontSize: size,
    height: .74,
    letterSpacing: size * -.012,
    leadingDistribution: TextLeadingDistribution.even,
    fontFeatures: const [FontFeature.tabularFigures()],
  );

  static TextStyle _words(double size, double height, FontWeight weight) =>
      TextStyle(
        fontFamily: 'SofiaSans',
        fontWeight: weight,
        fontSize: size,
        height: height,
      );
}
