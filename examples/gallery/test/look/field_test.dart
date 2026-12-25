import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:touchmark_gallery/look/look.dart';
import 'package:touchmark_gallery/look/parts.dart';
import 'package:touchmark_gallery/styles/bold/bold.dart';
import 'package:touchmark_gallery/styles/minimalist/minimalist.dart';
import 'package:touchmark_gallery/styles/style_app.dart';

import '../phone_view.dart';

void main() {
  final fade = find.byKey(const ValueKey('more below'));

  Future<void> show(WidgetTester tester, int rows, {bool hasButton = true}) =>
      tester.pumpWidget(
        MaterialApp(
          theme: Minimalist.light().theme,
          home: Builder(
            builder: (context) => Field(
              action: hasButton ? PinnedAction('Go', onPressed: () {}) : null,
              children: [
                for (var row = 0; row < rows; row++)
                  SizedBox(
                    height: 60,
                    child: Text('$row', style: Look.of(context).body),
                  ),
              ],
            ),
          ),
        ),
      );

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

  testWidgets('rows fade out above the button while more follow', (t) async {
    await show(t, 30);
    await t.pump();
    expect(fade, findsOneWidget);

    await t.drag(find.byType(CustomScrollView), const Offset(0, -5000));
    await t.pumpAndSettle();
    expect(fade, findsNothing);
  });

  testWidgets('nothing fades when everything fits', (t) async {
    await show(t, 3);
    await t.pump();
    expect(fade, findsNothing);
  });

  testWidgets('a label on two lines keeps its distance to the edge', (t) async {
    const label = 'Add something to the order before the shop closes';
    await t.pumpWidget(
      MaterialApp(
        theme: Minimalist.light().theme,
        home: MediaQuery.withClampedTextScaling(
          minScaleFactor: 2,
          child: Align(
            alignment: Alignment.bottomCenter,
            child: SizedBox(
              width: 360,
              child: PinnedAction(label, onPressed: () {}),
            ),
          ),
        ),
      ),
    );

    final button = t.getRect(find.byType(FilledButton));
    final words = t.getRect(find.text(label));
    expect(words.height, greaterThan(40));
    expect(words.top - button.top, greaterThanOrEqualTo(12));
    expect(button.bottom - words.bottom, greaterThanOrEqualTo(12));
  });

  testWidgets('nothing fades without something pinned', (t) async {
    await show(t, 30, hasButton: false);
    await t.pump();
    expect(fade, findsNothing);
  });
}
