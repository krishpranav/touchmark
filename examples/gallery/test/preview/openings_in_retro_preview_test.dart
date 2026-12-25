import '../openings/layouts.dart';
import '../styles/all_styles.dart';
import '../styles/style_preview.dart';

/// What is wrong here on purpose, and why.
const _meant = {
  'beside': {'sunken-picture': 'a grey lamp is for the day side of this style'},
  'pages': {
    'contrast': 'at 310% the line runs on below the button, whose color is measured with it',
  },
};

/// Wide letters are where a layout breaks first: every check, in this style.
void main() {
  final (_, light, dark) = styles.singleWhere((style) => style.$1 == 'retro');
  for (final (name, _, screen) in layouts) {
    previewStyle(
      '$name-in-retro',
      (light: light, dark: dark),
      screen,
      allow: _meant[name] ?? const {},
    );
  }
}
