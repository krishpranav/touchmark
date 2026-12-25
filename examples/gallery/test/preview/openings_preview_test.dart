import 'package:touchmark_flutter/preview.dart';
import 'package:touchmark_gallery/styles/style_app.dart';

import '../openings/layouts.dart';

void main() {
  for (final (name, look, screen) in layouts) {
    previewTest(
      'opening-$name',
      states: {PreviewState.full},
      app: (_) => StyleApp(light: look, dark: look, home: screen),
    );
  }
}
