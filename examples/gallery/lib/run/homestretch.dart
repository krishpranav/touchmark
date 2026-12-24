import 'package:material_ui/material_ui.dart';

/// Homestretch: one loud pink field, wine ink, white for what you ran.
///
/// Numbers are set as tall as the screen allows, because they are read at
/// arm's length and out of breath.
abstract final class Homestretch {
  static const pink = Color(0xFFFF7DAF);
  static const park = Color(0xFFF76CA2);
  static const pond = Color(0xFFE9528D);
  static const street = Color(0xFFFF99C2);
  static const wine = Color(0xFF45081F);
  static const wineRaised = Color(0xFF6A1739);
  static const white = Color(0xFFFFFFFF);

  static const margin = 20.0;
  static const controlHeight = 68.0;
  static const controlRadius = 18.0;

  static const _figures = 'SofiaSansExtraCondensed';
  static const _words = 'SofiaSans';

  /// Figures sit on their own height: no spare line around them.
  static TextStyle figure(double size, {Color color = wine}) => TextStyle(
    fontFamily: _figures,
    fontWeight: FontWeight.w900,
    fontSize: size,
    height: .74,
    letterSpacing: size * -.012,
    color: color,
    leadingDistribution: TextLeadingDistribution.even,
    fontFeatures: const [FontFeature.tabularFigures()],
  );

  static const label = TextStyle(
    fontFamily: _words,
    fontWeight: FontWeight.w700,
    fontSize: 17,
    height: 1.2,
    color: wine,
  );

  static const small = TextStyle(
    fontFamily: _words,
    fontWeight: FontWeight.w500,
    fontSize: 12,
    height: 1.3,
    color: wine,
  );

  static const action = TextStyle(
    fontFamily: _words,
    fontWeight: FontWeight.w700,
    fontSize: 21,
    height: 1.1,
  );

  static final theme = ThemeData(
    brightness: Brightness.light,
    fontFamily: _words,
    scaffoldBackgroundColor: pink,
    colorScheme: const ColorScheme.light(
      primary: wine,
      onPrimary: white,
      secondary: white,
      onSecondary: wine,
      surface: pink,
      onSurface: wine,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(controlHeight),
        textStyle: action,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(controlRadius)),
        ),
      ),
    ),
  );
}
