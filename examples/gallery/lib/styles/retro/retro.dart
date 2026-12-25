import 'package:material_ui/material_ui.dart';

import '../../look/look.dart';

typedef RetroColors = ({Color field, Color ink, Color raised, Color fault});

/// Retro: a roadside diner around 1974. Faded turquoise, four hot stripes, and
/// fat italic letters.
///
/// The stripes are not decoration: each one is a row you can tap.
abstract final class Retro {
  /// The wall. The stripes keep their colors on both.
  static const turquoise = (
    field: Color(0xFF8FCDBB),
    ink: Color(0xFF37130A),
    raised: Color(0xFFFFF0D4),
    fault: Color(0xFF8E1408),
  );
  static const avocado = (
    field: Color(0xFFC3C663),
    ink: Color(0xFF33170A),
    raised: Color(0xFFFFF0D4),
    fault: Color(0xFF8A1408),
  );

  static const mustard = Color(0xFFF4B32E);
  static const orange = Color(0xFFF08A3C);
  static const tomato = Color(0xFFBF3A20);
  static const brown = Color(0xFF37130A);

  /// From the top of the stack to the bottom.
  static const stripes = [
    Pair(mustard, brown),
    Pair(orange, brown),
    Pair(tomato, Color(0xFFFFF3DC)),
  ];

  static Look light([RetroColors colors = turquoise]) => _look(
    Brightness.light,
    field: colors.field,
    ink: colors.ink,
    raised: colors.raised,
    fault: colors.fault,
    fill: tomato,
    onFill: const Color(0xFFFFF3DC),
    signal: tomato,
    onSignal: const Color(0xFFFFF3DC),
  );

  /// Closing time: the brown takes over the wall.
  static Look dark() => _look(
    Brightness.dark,
    field: brown,
    ink: const Color(0xFFFFE6BE),
    raised: const Color(0xFF54241A),
    fault: const Color(0xFFFF9B80),
    fill: mustard,
    onFill: brown,
    signal: mustard,
    onSignal: brown,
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
    pairs: stripes,
    soft: Color.lerp(field, ink, .8)!,
    line: Color.lerp(field, ink, .26)!,
    figure: _script(120, 1, -2),
    headline: _script(40, 1.06, -.4),
    title: _script(23, 1.2, 0),
    body: _plain(19, 1.35, FontWeight.w500),
    label: _plain(16, 1.35, FontWeight.w500),
    radius: 18,
    stroke: 2,
    controlHeight: 62,
  );

  static TextStyle _script(double size, double height, double spacing) =>
      TextStyle(
        fontFamily: 'Shrikhand',
        fontSize: size,
        height: height,
        letterSpacing: spacing,
      );

  static TextStyle _plain(double size, double height, FontWeight weight) =>
      TextStyle(
        fontFamily: 'Jost',
        fontWeight: weight,
        fontSize: size,
        height: height,
      );
}
