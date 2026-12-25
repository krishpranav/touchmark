import '../openings/layouts.dart';
import '../styles/all_styles.dart';
import '../styles/style_preview.dart';

/// What is wrong here on purpose, and why.
const _meant = {
  'behind': {
    'sunken-picture': 'a black chair is for the day side of this style',
  },
};

/// Wide letters are where a layout breaks first: every check, in this style.
void main() {
  final (_, light, dark) = styles.singleWhere(
    (style) => style.$1 == 'brutalist',
  );
  for (final (name, _, screen) in layouts) {
    previewStyle(
      '$name-in-brutalist',
      (light: light, dark: dark),
      screen,
      allow: _meant[name] ?? const {},
    );
  }
}
