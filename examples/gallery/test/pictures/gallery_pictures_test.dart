import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:touchmark_gallery/gallery.dart';

import 'phone.dart';

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('the twelve styles, ${brightness.name}', (tester) async {
      await takePicture(
        tester,
        'gallery-${brightness.name}',
        const Gallery(),
        brightness: brightness,
      );
    });
  }
}
