import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:touchmark_gallery/look/parts.dart';
import 'package:touchmark_gallery/styles/bold/bold.dart';
import 'package:touchmark_gallery/styles/style_app.dart';

import '../phone_view.dart';

void main() {
  testWidgets('what rises out of the rest lies on top of the children', (
    tester,
  ) async {
    var taps = 0;
    await openOnPhone(
      tester,
      StyleApp(
        light: Bold.light(),
        dark: Bold.dark(),
        home: Field(
          rest: const SizedBox(),
          children: [
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => taps++,
              child: const SizedBox(height: 200, width: double.infinity),
            ),
          ],
        ),
      ),
    );

    final view = tester.widget<CustomScrollView>(find.byType(CustomScrollView));
    await tester.tapAt(const Offset(100, 100));

    expect(view.paintOrder, SliverPaintOrder.lastIsTop);
    expect(taps, 1);
  });
}
