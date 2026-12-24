import 'package:material_ui/material_ui.dart';

/// Larder: one yolk-yellow field, dark brown ink, and food at its real size.
///
/// The bowls bring every other color, so the interface brings none.
abstract final class Larder {
  static const yolk = Color(0xFFFFC52E);
  static const ink = Color(0xFF1E1206);

  /// Ink thinned with yolk: 7 to 1 on yolk.
  static const inkSoft = Color(0xFF53390F);
  static const hairline = Color(0x331E1206);
  static const white = Color(0xFFFFFFFF);

  /// An empty plate, until its picture has loaded.
  static const plate = Color(0xFFF7E3AE);
  static const bowlShadow = Color(0xFF7A4B00);

  static const margin = 20.0;
  static const radius = 16.0;
  static const controlHeight = 54.0;

  static const _family = 'Parkinsans';

  static const name = TextStyle(
    fontFamily: _family,
    fontWeight: FontWeight.w800,
    fontSize: 32,
    height: 1.02,
    letterSpacing: -.8,
    color: ink,
  );

  static const title = TextStyle(
    fontFamily: _family,
    fontWeight: FontWeight.w800,
    fontSize: 19,
    height: 1.2,
    letterSpacing: -.2,
    color: ink,
  );

  static const body = TextStyle(
    fontFamily: _family,
    fontWeight: FontWeight.w500,
    fontSize: 15.5,
    height: 1.38,
    color: inkSoft,
  );

  static const action = TextStyle(
    fontFamily: _family,
    fontWeight: FontWeight.w800,
    fontSize: 17,
    height: 1.2,
  );

  static const shape = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(radius)),
  );

  static final theme = ThemeData(
    brightness: Brightness.light,
    fontFamily: _family,
    scaffoldBackgroundColor: yolk,
    colorScheme: const ColorScheme.light(
      primary: ink,
      onPrimary: yolk,
      surface: yolk,
      onSurface: ink,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, controlHeight),
        padding: const EdgeInsets.symmetric(horizontal: 22),
        textStyle: action,
        shape: shape,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: ink,
        minimumSize: const Size(0, 48),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        textStyle: action,
        side: const BorderSide(color: ink, width: 2),
        shape: shape,
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        foregroundColor: ink,
        minimumSize: const Size(48, 48),
      ),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
    ),
  );
}
