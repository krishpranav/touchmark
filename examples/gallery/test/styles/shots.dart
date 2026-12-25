import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:touchmark_gallery/look/look.dart';
import 'package:touchmark_gallery/styles/style_app.dart';

import '../openings/layouts.dart';
import '../pictures/phone.dart';

/// Takes [screen] in both looks: `build/pictures/<name>-light.png` and dark.
void takeBoth(
  String name, {
  required Look light,
  required Look dark,
  required Widget Function() screen,
  Future<void> Function(WidgetTester tester)? before,
}) {
  for (final brightness in Brightness.values.reversed) {
    testWidgets('$name ${brightness.name}', (tester) async {
      await takePicture(
        tester,
        '$name-${brightness.name}',
        StyleApp(light: light, dark: dark, home: screen()),
        brightness: brightness,
        before: before,
      );
    });
  }
}

/// Takes all seven layouts in one style. Nothing may overflow in any of them.
void takeLayouts(String style, {required Look light, required Look dark}) {
  for (final (layout, _, screen) in layouts) {
    takeBoth(
      '$layout-in-$style',
      light: light,
      dark: dark,
      screen: () => screen,
    );
  }
}
