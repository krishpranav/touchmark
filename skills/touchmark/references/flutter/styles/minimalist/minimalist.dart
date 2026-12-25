import 'package:material_ui/material_ui.dart';

import '../../look/look.dart';

/// Minimalist: pure white, one ink, one weight, three sizes.
///
/// Color comes only from the thing on the screen. There are no cards, no lines
/// between rows and no icons where a word will do.
abstract final class Minimalist {
  /// One ink does all the writing. Black is the plainest; the others turn the
  /// whole app blue or green without adding a second color.
  static const black = (Color(0xFF0A0A0A), Color(0xFFFFFFFF));
  static const blue = (Color(0xFF1322C9), Color(0xFFBFC8FF));
  static const pine = (Color(0xFF0B4A33), Color(0xFFB8E6CF));

  static Look light([(Color, Color) ink = black]) => _look(
    brightness: Brightness.light,
    field: const Color(0xFFFFFFFF),
    ink: ink.$1,
    soft: Color.lerp(const Color(0xFFFFFFFF), ink.$1, .62)!,
    line: Color.lerp(const Color(0xFFFFFFFF), ink.$1, .13)!,
    raised: const Color(0xFFFFFFFF),
    fault: const Color(0xFFC4220A),
  );

  static Look dark([(Color, Color) ink = black]) => _look(
    brightness: Brightness.dark,
    field: const Color(0xFF000000),
    ink: ink.$2,
    soft: Color.lerp(const Color(0xFF000000), ink.$2, .64)!,
    line: Color.lerp(const Color(0xFF000000), ink.$2, .2)!,
    raised: const Color(0xFF1B1B1B), // Black on black would have no edge.
    fault: const Color(0xFFFF8166),
  );

  /// Large names that are not chosen: 3 to 1, which is enough at 44 points.
  static Color unchosen(Look look) =>
      Color.lerp(look.field, look.ink, look.isDark ? .42 : .44)!;

  static Look _look({
    required Brightness brightness,
    required Color field,
    required Color ink,
    required Color soft,
    required Color line,
    required Color raised,
    required Color fault,
  }) => Look(
    brightness: brightness,
    field: field,
    ink: ink,
    soft: soft,
    line: line,
    raised: raised,
    fill: ink,
    onFill: field,
    signal: ink,
    onSignal: field,
    fault: fault,
    figure: _type(160, 1, -9),
    headline: _type(44, 1.18, -1.6),
    title: _type(18, 1.3, 0),
    body: _type(18, 1.45, 0),
    label: _type(15, 1.4, 0),
    radius: 14,
    controlHeight: 60,
  );

  static TextStyle _type(double size, double height, double spacing) =>
      TextStyle(
        fontFamily: 'HostGrotesk',
        fontSize: size,
        height: height,
        letterSpacing: spacing,
      );
}
