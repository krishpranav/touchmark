import 'package:material_ui/material_ui.dart';

import '../../look/look.dart';

/// Editorial: a newspaper's pink page, a tall narrow serif, one photograph as
/// wide as the phone, and text set to be read.
///
/// Everything is type or a photograph. Rows are parted by a hairline, and the
/// page color shows wherever there is no picture.
abstract final class Editorial {
  static const pink = (Color(0xFFF7D9CD), Color(0xFF1C1210));
  static const sky = (Color(0xFFCFE4EE), Color(0xFF0C1A24));
  static const lime = (Color(0xFFE3EBB4), Color(0xFF171A08));

  /// [page] is the paper and the ink. By night they trade places.
  static Look light([(Color, Color) page = pink]) =>
      _look(Brightness.light, field: page.$1, ink: page.$2);

  static Look dark([(Color, Color) page = pink]) =>
      _look(Brightness.dark, field: page.$2, ink: page.$1);

  static Look _look(
    Brightness brightness, {
    required Color field,
    required Color ink,
  }) {
    final isLight = brightness == Brightness.light;
    return Look(
      brightness: brightness,
      field: field,
      ink: ink,
      soft: Color.lerp(field, ink, isLight ? .72 : .66)!,
      line: Color.lerp(field, ink, isLight ? .28 : .3)!,
      raised: Color.lerp(field, isLight ? const Color(0xFFFFFFFF) : ink, .08)!,
      fill: ink,
      onFill: field,
      signal: isLight ? const Color(0xFFA3171F) : const Color(0xFFFF9C8F),
      onSignal: field,
      pairs: [
        for (final (paper, ink) in [pink, sky, lime])
          isLight ? Pair(paper, ink) : Pair(ink, paper),
      ],
      fault: isLight ? const Color(0xFFA3171F) : const Color(0xFFFF9C8F),
      figure: _narrow(86, .92, -2.4),
      headline: _narrow(46, .98, -.9),
      title: _narrow(26, 1.08, -.2),
      body: _text(18, 1.48),
      label: _text(15, 1.35),
      radius: 2,
      controlHeight: 54,
    );
  }

  static TextStyle _narrow(double size, double height, double spacing) =>
      TextStyle(
        fontFamily: 'LibreCaslonCondensed',
        fontWeight: FontWeight.w500,
        fontSize: size,
        height: height,
        letterSpacing: spacing,
      );

  static TextStyle _text(double size, double height) =>
      TextStyle(fontFamily: 'Newsreader', fontSize: size, height: height);
}
