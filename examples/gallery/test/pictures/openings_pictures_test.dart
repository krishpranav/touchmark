import 'package:flutter_test/flutter_test.dart';
import 'package:touchmark_gallery/styles/style_app.dart';

import '../openings/layouts.dart';
import 'phone.dart';

void main() {
  for (final (name, look, screen) in layouts) {
    testWidgets(
      name,
      (tester) => takePicture(
        tester,
        'opening-$name',
        StyleApp(light: look, dark: look, home: screen),
      ),
    );
  }
}
