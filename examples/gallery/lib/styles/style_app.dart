import 'package:material_ui/material_ui.dart';

import '../look/look.dart';

/// An app that wears [light] by day and [dark] by night.
class StyleApp extends StatelessWidget {
  const StyleApp({
    required this.light,
    required this.dark,
    required this.home,
    super.key,
  });

  final Look light;
  final Look dark;
  final Widget home;

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: light.theme,
    darkTheme: dark.theme,
    home: home,
  );
}

/// Dresses one screen, or one small app, inside an app that looks different.
class Dressed extends StatelessWidget {
  const Dressed({
    required this.light,
    required this.dark,
    required this.child,
    super.key,
  });

  final Look light;
  final Look dark;
  final Widget child;

  @override
  Widget build(BuildContext context) => Theme(
    data: MediaQuery.platformBrightnessOf(context) == Brightness.dark
        ? dark.theme
        : light.theme,
    child: child,
  );
}
