import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:touchmark_gallery/sleep/sleep_app.dart';
import 'package:touchmark_gallery/sleep/stage_chart.dart';

import '../phone_view.dart';

void main() {
  testWidgets('steps back through nights and stops at both ends', (
    tester,
  ) async {
    await openOnPhone(tester, const SleepApp());
    await tester.tap(find.byTooltip('Night before'));
    await tester.pump();
    expect(find.text('Tuesday night'), findsOneWidget);
    await tester.tap(find.byTooltip('Night before'));
    await tester.pump();
    expect(find.text('Monday night'), findsOneWidget);
    await tester.tap(find.byTooltip('Night before'));
    await tester.pump();
    expect(find.text('Monday night'), findsOneWidget);
    await tester.tap(find.byTooltip('Night after'));
    await tester.pump();
    expect(find.text('Tuesday night'), findsOneWidget);
  });

  testWidgets('touching the chart reads out that phase', (tester) async {
    await openOnPhone(tester, const SleepApp());
    final plot = tester.getRect(
      find.byWidgetPredicate(
        (widget) => widget is CustomPaint && widget.painter is StagePainter,
      ),
    );
    await tester.tapAt(plot.centerLeft + const Offset(1, 0));
    await tester.pump();
    expect(find.text('Awake for 9 min, from 23:04 to 23:13.'), findsOneWidget);
    await tester.dragFrom(
      plot.centerLeft + const Offset(1, 0),
      Offset(plot.width - 3, 0),
    );
    await tester.pump();
    expect(find.text('Light for 30 min, from 06:11 to 06:41.'), findsOneWidget);
  });

  testWidgets('sets an alarm and turns it off again', (tester) async {
    await openOnPhone(tester, const SleepApp());
    await tester.tap(find.text("Set tonight's alarm"));
    await tester.pumpAndSettle();
    await tester.drag(
      find.byType(ListWheelScrollView).first,
      const Offset(0, -105),
    );
    await tester.pumpAndSettle();
    expect(find.text('8 h 15 min of sleep'), findsOneWidget);
    await tester.tap(find.text('Set alarm for 07:30'));
    await tester.pump();
    await tester.tap(find.text('Turn off 07:30'));
    await tester.pump();
    expect(find.text('Set alarm for 07:30'), findsOneWidget);
  });

  testWidgets('switches days and the gentle alarm', (tester) async {
    await openOnPhone(tester, const SleepApp());
    await tester.tap(find.text("Set tonight's alarm"));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Saturday'));
    await tester.pump();
    await tester.tap(find.text('Wake me in light sleep'));
    await tester.pumpAndSettle();
    expect(tester.widget<Switch>(find.byType(Switch)).value, isFalse);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Saturday')),
      isSemantics(isSelected: true),
    );
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Last night'), findsOneWidget);
  });
}
