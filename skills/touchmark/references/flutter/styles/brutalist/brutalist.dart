import 'package:material_ui/material_ui.dart';

import '../../look/look.dart';

typedef BrutalistColors = ({Color field, Color ink, Color raised, Color fault});

/// Brutalist: concrete, black rules as thick as a marker, and type too big for
/// the page.
///
/// No corner is round and nothing casts a shadow. Photographs are raw things on
/// the bare field. One signal color, and it means buy.
abstract final class Brutalist {
  /// The bare wall. The signal color is chosen apart from it.
  static const concrete = (
    field: Color(0xFFCFD1CC),
    ink: Color(0xFF000000),
    raised: Color(0xFFFFFFFF),
    fault: Color(0xFFA80000),
  );
  static const white = (
    field: Color(0xFFFFFFFF),
    ink: Color(0xFF000000),
    raised: Color(0xFFFFFFFF),
    fault: Color(0xFFB00000),
  );

  static const green = Color(0xFF2BFF66);
  static const orange = Color(0xFFFF6A2B);
  static const cyan = Color(0xFF3DE0FF);

  static Look light({
    BrutalistColors colors = concrete,
    Color signal = green,
  }) => _look(
    Brightness.light,
    field: colors.field,
    ink: colors.ink,
    raised: colors.raised,
    fault: colors.fault,
    fill: colors.ink,
    onFill: const Color(0xFFFFFFFF),
    signal: signal,
    onSignal: colors.ink,
  );

  static Look dark({Color signal = green}) => _look(
    Brightness.dark,
    field: const Color(0xFF000000),
    ink: const Color(0xFFE4E6E1),
    raised: const Color(0xFF1E1E1E),
    fault: const Color(0xFFFF7B6E),
    fill: signal,
    onFill: const Color(0xFF000000),
    signal: signal,
    onSignal: const Color(0xFF000000),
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
    soft: Color.lerp(field, ink, .8)!,
    line: ink,
    figure: _heavy(130, .9, -4),
    headline: _heavy(36, 1.04, -1),
    title: _heavy(19, 1.2, 0),
    body: _mono(15, 1.45),
    label: _mono(13, 1.4),
    radius: 0,
    stroke: 3,
    controlHeight: 68,
    margin: 16,
  );

  static TextStyle _heavy(double size, double height, double spacing) =>
      TextStyle(
        fontFamily: 'DelaGothicOne',
        fontSize: size,
        height: height,
        letterSpacing: spacing,
      );

  static TextStyle _mono(double size, double height) => TextStyle(
    fontFamily: 'MartianMono',
    fontSize: size,
    height: height,
    letterSpacing: -.4,
  );
}
