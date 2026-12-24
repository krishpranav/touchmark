import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fonts.dart';

/// Opens [app] at the size of a current phone.
Future<void> openOnPhone(WidgetTester tester, Widget app) async {
  await tester.runAsync(loadFonts);
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = const Size(393, 852);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(home: app));
  await tester.pump();
}
