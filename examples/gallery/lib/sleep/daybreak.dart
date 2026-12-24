import 'package:material_ui/material_ui.dart';

import 'night.dart';

/// Daybreak: the sky at the hour you open the app, and quiet type on it.
abstract final class Daybreak {
  // Morning
  static const ink = Color(0xFF0F2444);
  static const inkSoft = Color(0xFF263E61);
  static const hairline = Color(0x290F2444);
  static const water = Color(0xFFC3CDD3);

  // Evening
  static const white = Color(0xFFFFFFFF);
  static const night = Color(0xFF000000);
  static const nightSoft = Color(0xFFA9A2A8);
  static const lamp = Color(0xFFFFB968);
  static const lampDim = Color(0xFF3B2A1A);
  static const lampInk = Color(0xFF2A1400);
  static const skyInk = Color(0xFF2B1216);

  static const margin = 20.0;
  static const radius = 16.0;
  static const controlHeight = 58.0;

  static const _family = 'InstrumentSans';
  static const _tabular = [FontFeature.tabularFigures()];

  static const title = TextStyle(
    fontFamily: _family,
    fontWeight: FontWeight.w600,
    fontSize: 22,
    height: 1.2,
    letterSpacing: -.3,
    color: ink,
  );

  static const body = TextStyle(
    fontFamily: _family,
    fontWeight: FontWeight.w500,
    fontSize: 17,
    height: 1.35,
    color: ink,
    fontFeatures: _tabular,
  );

  static const small = TextStyle(
    fontFamily: _family,
    fontWeight: FontWeight.w500,
    fontSize: 13.5,
    height: 1.25,
    color: inkSoft,
    fontFeatures: _tabular,
  );

  static const action = TextStyle(
    fontFamily: _family,
    fontWeight: FontWeight.w600,
    fontSize: 18,
    height: 1.2,
    fontFeatures: _tabular,
  );

  static TextStyle figure(double size, {Color color = ink}) => TextStyle(
    fontFamily: _family,
    fontWeight: FontWeight.w400,
    fontSize: size,
    height: 1,
    letterSpacing: size * -.045,
    color: color,
  );

  static Color stage(Stage stage) => switch (stage) {
    Stage.awake => const Color(0xFFDD5529),
    Stage.rem => const Color(0xFF4C8AD6),
    Stage.light => const Color(0xFF2E61A8),
    Stage.deep => const Color(0xFF11294F),
  };

  static final morning = _theme(Brightness.light, action: ink, onAction: white);
  static final evening = _theme(
    Brightness.dark,
    action: lamp,
    onAction: lampInk,
  );

  static ThemeData _theme(
    Brightness brightness, {
    required Color action,
    required Color onAction,
  }) {
    final isLight = brightness == Brightness.light;
    return ThemeData(
      brightness: brightness,
      fontFamily: _family,
      scaffoldBackgroundColor: isLight ? water : night,
      colorScheme: ColorScheme.fromSeed(
        seedColor: action,
        brightness: brightness,
        primary: action,
        onPrimary: onAction,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: action,
          foregroundColor: onAction,
          minimumSize: const Size.fromHeight(controlHeight),
          textStyle: Daybreak.action,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(radius)),
          ),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: isLight ? ink : white,
          disabledForegroundColor: (isLight ? ink : white).withValues(
            alpha: .3,
          ),
          minimumSize: const Size(48, 48),
        ),
      ),
    );
  }
}
