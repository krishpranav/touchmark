import 'package:material_ui/material_ui.dart';
import 'package:touchmark_flutter/preview.dart';
import 'package:touchmark_gallery/look/look.dart';
import 'package:touchmark_gallery/styles/parts_screen.dart';
import 'package:touchmark_gallery/styles/style_app.dart';

typedef Looks = ({Look light, Look dark});

/// Holds [screen] to every check, dressed in [looks].
void previewStyle(
  String name,
  Looks looks,
  Widget screen, {
  Map<String, String> allow = const {},
}) => previewTest(
  name,
  states: {PreviewState.full},
  allow: allow,
  app: (_) => StyleApp(light: looks.light, dark: looks.dark, home: screen),
);

/// The form, the error and the menu that every style has to be able to dress.
void previewParts(String style, Looks looks) {
  const quiet = {'hole': 'an error says little, and says it at the top'};
  previewStyle('$style-parts', looks, const PartsScreen());
  previewStyle('$style-trouble', looks, const TroubleScreen(), allow: quiet);
  previewStyle(
    '$style-menu',
    looks,
    const TroubleScreen(isMenuOpen: true),
    allow: quiet,
  );
}
