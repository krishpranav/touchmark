import 'package:touchmark_gallery/styles/parts_screen.dart';

import 'all_styles.dart';
import 'shots.dart';

void main() {
  for (final (name, light, dark) in styles) {
    takeBoth('$name-parts', light: light, dark: dark, screen: PartsScreen.new);
    takeBoth(
      '$name-trouble',
      light: light,
      dark: dark,
      screen: () => const TroubleScreen(isMenuOpen: true),
    );
  }
}
