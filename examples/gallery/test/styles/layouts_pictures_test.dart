import 'all_styles.dart';
import 'shots.dart';

void main() {
  for (final (name, light, dark) in styles) {
    takeLayouts(name, light: light, dark: dark);
  }
}
