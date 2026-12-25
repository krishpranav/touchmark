import 'package:material_ui/material_ui.dart';

import '../../look/look.dart';

typedef LuxuryColors = ({Color field, Color ink, Color raised, Color fault});

/// Luxury: one precious thing, larger than the phone, and very few words.
///
/// The words stand in the middle, under the thing, in light Roman letters.
/// There is no gold and no black: the thing brings all the shine.
abstract final class Luxury {
  /// A pale stone and its darkest shade.
  static const blush = (
    field: Color(0xFFE9D3CA),
    ink: Color(0xFF2E0A19),
    raised: Color(0xFFF5E8E2),
    fault: Color(0xFFA31226),
  );
  static const sage = (
    field: Color(0xFFCFDACB),
    ink: Color(0xFF0E2B1F),
    raised: Color(0xFFE6ECE3),
    fault: Color(0xFF9C1222),
  );
  static const ice = (
    field: Color(0xFFCBD6E4),
    ink: Color(0xFF0B1836),
    raised: Color(0xFFE4EAF2),
    fault: Color(0xFFA01024),
  );

  static Look light([LuxuryColors colors = blush]) => _look(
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

  /// The same pair turned over: a deep room, lit from the thing.
  static Look dark([LuxuryColors colors = blush]) {
    final field = Color.lerp(colors.ink, const Color(0xFF000000), .22)!;
    return _look(
      Brightness.dark,
      field: field,
      ink: colors.raised,
      raised: Color.lerp(field, colors.raised, .12)!,
      fault: const Color(0xFFFF9A8F),
      fill: colors.raised,
      onFill: field,
      signal: colors.raised,
      onSignal: field,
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
    soft: Color.lerp(field, ink, .76)!,
    line: Color.lerp(field, ink, .24)!,
    figure: _roman(130, .95, -3),
    headline: _roman(46, 1.04, -.4),
    title: _roman(25, 1.2, 0),
    body: _plain(17, 1.45),
    label: _plain(15, 1.4),
    radius: 0,
    stroke: .5,
    controlHeight: 60,
    margin: 24,
  );

  static TextStyle _roman(double size, double height, double spacing) =>
      TextStyle(
        fontFamily: 'Bellefair',
        fontSize: size,
        height: height,
        letterSpacing: spacing,
      );

  static TextStyle _plain(double size, double height) =>
      TextStyle(fontFamily: 'HankenGrotesk', fontSize: size, height: height);
}
