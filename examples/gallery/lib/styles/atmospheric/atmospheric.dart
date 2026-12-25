import 'package:material_ui/material_ui.dart';

import '../../look/look.dart';

typedef AtmosphericColors = ({
  Color field,
  Color ink,
  Color raised,
  Color fault,
});

/// Atmospheric: the sky at the hour the app is opened, and quiet type on it.
///
/// The photograph is the field. The colors here are what it melts into, and
/// what reads on it.
abstract final class Atmospheric {
  /// The water under a pale sky, and the ink that reads on both.
  static const morning = (
    field: Color(0xFFC3CDD3),
    ink: Color(0xFF0F2444),
    raised: Color(0xFFE6EBEE),
    fault: Color(0xFFA01B12),
  );
  static const fog = (
    field: Color(0xFFD7DCDD),
    ink: Color(0xFF1B2A2E),
    raised: Color(0xFFEEF1F1),
    fault: Color(0xFF9A1A12),
  );

  static Look light([AtmosphericColors colors = morning]) => _look(
    Brightness.light,
    field: colors.field,
    ink: colors.ink,
    raised: colors.raised,
    fault: colors.fault,
    fill: colors.ink,
    onFill: const Color(0xFFFFFFFF),
    signal: colors.ink,
    onSignal: const Color(0xFFFFFFFF),
  );

  /// After sunset. The last warm light is on the button.
  static Look dark() => _look(
    Brightness.dark,
    field: const Color(0xFF000000),
    ink: const Color(0xFFFFFFFF),
    raised: const Color(0xFF1C1A1C),
    fault: const Color(0xFFFF8A73),
    fill: const Color(0xFFFFB968),
    onFill: const Color(0xFF2A1400),
    signal: const Color(0xFFFFB968),
    onSignal: const Color(0xFF2A1400),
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
    soft: Color.lerp(field, ink, brightness == Brightness.light ? .84 : .68)!,
    line: Color.lerp(field, ink, .18)!,
    figure: figure(150),
    headline: _type(36, 1.12, -1, FontWeight.w500),
    title: _type(22, 1.2, -.3, FontWeight.w600),
    body: _type(17, 1.38, 0),
    label: _type(14, 1.3, 0),
    controlHeight: 58,
  );

  /// Any size, as light and as close as a clock's.
  static TextStyle figure(double size) =>
      _type(size, 1, size * -.045, FontWeight.w400);

  static TextStyle _type(
    double size,
    double height,
    double spacing, [
    FontWeight weight = FontWeight.w500,
  ]) => TextStyle(
    fontFamily: 'InstrumentSans',
    fontWeight: weight,
    fontSize: size,
    height: height,
    letterSpacing: spacing,
    fontFeatures: const [FontFeature.tabularFigures()],
  );
}
