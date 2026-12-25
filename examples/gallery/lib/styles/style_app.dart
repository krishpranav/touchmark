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
