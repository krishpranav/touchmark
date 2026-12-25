import 'package:material_ui/material_ui.dart';

/// Two colors that read on each other.
@immutable
class Pair {
  const Pair(this.field, this.ink);

  final Color field;
  final Color ink;
}

/// How well [one] reads on [other], from 1 to 21.
double contrast(Color one, Color other) {
  final a = one.computeLuminance() + .05;
  final b = other.computeLuminance() + .05;
  return a > b ? a / b : b / a;
}

extension SizedType on TextStyle {
  /// The same type at another size, its letters as close as before.
  TextStyle sized(double size) => copyWith(
    fontSize: size,
    letterSpacing: letterSpacing == null
        ? null
        : letterSpacing! * size / fontSize!,
  );
}

/// What a style is made of: colors, type, corners and lines. It never says
/// what a screen shows or where, so any layout can wear any look.
///
/// [theme] turns it into a [ThemeData] that also dresses Flutter's own buttons,
/// fields, switches and bars. Inside a screen, [Look.of] has the rest.
@immutable
class Look extends ThemeExtension<Look> {
  const Look({
    required this.brightness,
    required this.field,
    required this.ink,
    required this.soft,
    required this.line,
    required this.raised,
    required this.fill,
    required this.onFill,
    required this.signal,
    required this.onSignal,
    required this.fault,
    required this.figure,
    required this.headline,
    required this.title,
    required this.body,
    required this.label,
    this.pairs = const [],
    this.radius = 16,
    this.stroke = 1,
    this.controlHeight = 56,
    this.margin = 20,
  });

  static Look of(BuildContext context) => Theme.of(context).extension<Look>()!;

  final Brightness brightness;
  bool get isDark => brightness == Brightness.dark;

  /// The whole screen, bars included.
  final Color field;

  /// Text and icons: 6 to 1 on [field], 7 where the color allows it.
  final Color ink;

  /// Second-rank text: 4.5 to 1 on [field] and on [raised].
  final Color soft;

  /// Between rows.
  final Color line;

  /// Sheets, menus and the inside of fields.
  final Color raised;

  /// The one filled button.
  final Color fill;
  final Color onFill;

  /// The one thing that is chosen, live or late.
  final Color signal;
  final Color onSignal;

  static const _readable = 3.0; // For type from 24 points up.

  /// The ink, thinned with the field until it only just reads at [least] to 1.
  Color thinned(double least) {
    const step = .02;
    var share = step;
    while (share < 1 &&
        contrast(Color.lerp(field, ink, share)!, field) < least) {
      share += step;
    }
    return Color.lerp(field, ink, share)!;
  }

  /// The signal as large type on [field]. Where it would be too weak, the ink.
  Color get accent => contrast(signal, field) < _readable ? ink : signal;

  /// Something failed. 4.5 to 1 on [field].
  final Color fault;

  /// More fields, for rows and pages that each have a color of their own.
  final List<Pair> pairs;

  /// The color of row or page [index]. A look without [pairs] has only its
  /// field, and parts them by a line.
  Pair pairAt(int index) =>
      pairs.isEmpty ? Pair(field, ink) : pairs[index % pairs.length];

  static const _apart = 2.5; // Less, and two areas look like one.

  /// The button's color on a [ground] that isn't the look's own. The two of
  /// the ground, turned over, where the button would melt into it.
  Pair fillOn(Pair ground) => contrast(fill, ground.field) < _apart
      ? Pair(ground.ink, ground.field)
      : Pair(fill, onFill);

  /// From 60 points up: a number, a name, a time.
  final TextStyle figure;

  /// 28 to 44.
  final TextStyle headline;

  /// 18 to 24.
  final TextStyle title;

  /// 16 to 19.
  final TextStyle body;

  /// 13 to 15.
  final TextStyle label;

  final double radius;
  final double stroke;
  final double controlHeight;

  /// From the side of the screen to the text.
  final double margin;

  OutlinedBorder get shape =>
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius));

  BorderSide get rule => BorderSide(color: line, width: stroke);

  TextStyle get button =>
      title.copyWith(fontSize: title.fontSize!.clamp(17, 22), height: 1.2);

  ThemeData get theme => ThemeData(
    brightness: brightness,
    extensions: [this],
    fontFamily: body.fontFamily,
    scaffoldBackgroundColor: field,
    splashFactory: InkSparkle.splashFactory,
    colorScheme: _colors,
    textTheme: _text,
    appBarTheme: AppBarThemeData(
      backgroundColor: field,
      foregroundColor: ink,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleSpacing: margin,
      titleTextStyle: title.copyWith(color: ink),
    ),
    dividerTheme: DividerThemeData(
      color: line,
      thickness: stroke,
      space: stroke,
    ),
    filledButtonTheme: FilledButtonThemeData(style: _filled),
    outlinedButtonTheme: OutlinedButtonThemeData(style: _outlined),
    textButtonTheme: TextButtonThemeData(style: _plain),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        foregroundColor: ink,
        minimumSize: const Size.square(48),
        iconSize: 24,
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(style: _segments),
    inputDecorationTheme: _inputs,
    switchTheme: SwitchThemeData(
      thumbColor: _when(selected: onFill, otherwise: soft),
      trackColor: _when(selected: fill, otherwise: raised),
      trackOutlineColor: _when(selected: fill, otherwise: soft),
      trackOutlineWidth: WidgetStatePropertyAll(stroke < 2 ? 2 : stroke),
      padding: EdgeInsets.zero, // So it ends on the margin.
    ),
    checkboxTheme: CheckboxThemeData(
      fillColor: _when(selected: fill, otherwise: Colors.transparent),
      checkColor: WidgetStatePropertyAll(onFill),
      side: BorderSide(color: soft, width: 2),
      shape: RoundedRectangleBorder(
        // Never round, or it reads as a choice of one.
        borderRadius: BorderRadius.circular((radius / 3).clamp(0, 5)),
      ),
    ),
    sliderTheme: SliderThemeData(
      activeTrackColor: ink,
      inactiveTrackColor: line,
      thumbColor: ink,
      overlayColor: ink.withValues(alpha: .1),
      trackHeight: stroke < 3 ? 3 : stroke,
      padding: EdgeInsets.symmetric(horizontal: margin, vertical: 12),
    ),
    navigationBarTheme: _tabs,
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: raised,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
      dragHandleColor: soft,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(radius)),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: ink,
      contentTextStyle: body.copyWith(color: field),
      actionTextColor: field,
      behavior: SnackBarBehavior.floating,
      elevation: 0,
      shape: shape,
    ),
    listTileTheme: ListTileThemeData(
      contentPadding: EdgeInsets.symmetric(horizontal: margin),
      minTileHeight: controlHeight,
      titleTextStyle: body.copyWith(color: ink),
      subtitleTextStyle: label.copyWith(color: soft),
      leadingAndTrailingTextStyle: body.copyWith(color: ink),
      iconColor: ink,
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: ink,
      linearTrackColor: line,
      circularTrackColor: line,
    ),
  );

  ColorScheme get _colors =>
      (brightness == Brightness.light
              ? const ColorScheme.light()
              : const ColorScheme.dark())
          .copyWith(
            primary: fill,
            onPrimary: onFill,
            secondary: signal,
            onSecondary: onSignal,
            secondaryContainer: signal,
            onSecondaryContainer: onSignal,
            surface: field,
            onSurface: ink,
            onSurfaceVariant: soft,
            surfaceContainerHighest: raised,
            outline: soft,
            outlineVariant: line,
            error: fault,
            onError: field,
          );

  TextTheme get _text => TextTheme(
    displayLarge: figure.copyWith(color: ink),
    headlineLarge: headline.copyWith(color: ink),
    titleLarge: title.copyWith(color: ink),
    bodyLarge: body.copyWith(color: ink),
    bodyMedium: body.copyWith(color: ink),
    labelLarge: button.copyWith(color: ink),
    labelMedium: label.copyWith(color: soft),
  );

  Size get _buttonSize => Size(64, controlHeight);
  EdgeInsets get _buttonPadding => const EdgeInsets.symmetric(horizontal: 24);
  double get _edge => stroke < 1.5 ? 1.5 : stroke;

  ButtonStyle get _filled => FilledButton.styleFrom(
    backgroundColor: fill,
    foregroundColor: onFill,
    disabledBackgroundColor: ink.withValues(alpha: .12), // On any ground.
    disabledForegroundColor: Color.lerp(field, ink, .9),
    minimumSize: _buttonSize,
    padding: _buttonPadding,
    textStyle: button,
    shape: shape,
  );

  ButtonStyle get _outlined => OutlinedButton.styleFrom(
    foregroundColor: ink,
    minimumSize: _buttonSize,
    padding: _buttonPadding,
    textStyle: button,
    side: BorderSide(color: ink, width: _edge),
    shape: shape,
  );

  ButtonStyle get _plain => TextButton.styleFrom(
    foregroundColor: ink,
    minimumSize: const Size.square(48),
    padding: EdgeInsets.zero,
    textStyle: body.copyWith(
      decoration: TextDecoration.underline,
      decorationThickness: 1,
    ),
    shape: shape,
  );

  ButtonStyle get _segments => ButtonStyle(
    minimumSize: const WidgetStatePropertyAll(Size(48, 48)),
    textStyle: WidgetStatePropertyAll(body),
    backgroundColor: _when(selected: ink, otherwise: Colors.transparent),
    foregroundColor: _when(selected: field, otherwise: ink),
    side: WidgetStatePropertyAll(BorderSide(color: ink, width: _edge)),
    shape: WidgetStatePropertyAll(shape),
  );

  InputDecorationThemeData get _inputs {
    OutlineInputBorder edge(Color color, double width) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(radius),
      borderSide: BorderSide(color: color, width: width),
    );
    return InputDecorationThemeData(
      filled: true,
      fillColor: raised,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 17),
      hintStyle: body.copyWith(color: soft),
      helperStyle: label.copyWith(color: soft),
      errorStyle: label.copyWith(color: fault),
      errorMaxLines: 3,
      enabledBorder: edge(soft, _edge),
      focusedBorder: edge(ink, _edge + 1),
      errorBorder: edge(fault, _edge),
      focusedErrorBorder: edge(fault, _edge + 1),
    );
  }

  NavigationBarThemeData get _tabs => NavigationBarThemeData(
    backgroundColor: field,
    surfaceTintColor: Colors.transparent,
    elevation: 0,
    height: 64,
    indicatorColor: Colors.transparent,
    iconTheme: WidgetStateProperty.resolveWith(
      (states) => IconThemeData(
        size: 26,
        color: states.contains(WidgetState.selected) ? ink : soft,
      ),
    ),
    labelTextStyle: WidgetStateProperty.resolveWith(
      (states) => label.copyWith(
        color: states.contains(WidgetState.selected) ? ink : soft,
      ),
    ),
  );

  static WidgetStateProperty<Color> _when({
    required Color selected,
    required Color otherwise,
  }) => WidgetStateProperty.resolveWith(
    (states) => states.contains(WidgetState.selected) ? selected : otherwise,
  );

  @override
  Look copyWith() => this;

  /// Looks change at once: halfway between two of them nothing would be legible.
  @override
  Look lerp(covariant Look? other, double t) => t < .5 ? this : other ?? this;
}
