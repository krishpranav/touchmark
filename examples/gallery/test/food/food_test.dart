import 'package:flutter_test/flutter_test.dart';
import 'package:touchmark_gallery/food/food_app.dart';
import 'package:touchmark_gallery/food/menu.dart';
import 'package:touchmark_gallery/food/order.dart';

import '../phone_view.dart';

void main() {
  final bibimbap = OrderLine(dish: menu.first);

  group('an order', () {
    test('adds size and extras to the price, times the quantity', () {
      final line = bibimbap.copyWith(
        size: BowlSize.large,
        extras: {Extra.egg},
        quantity: 2,
      );
      expect(line.pence, 2 * (1250 + 250 + 120));
      expect(line.choices, 'Large, soft egg');
    });

    test('joins two of the same bowl', () {
      final order = const Order().add(bibimbap).add(bibimbap);
      expect(order.lines.single.quantity, 2);
      expect(order.bowls, 2);
    });

    test('keeps different bowls apart', () {
      final order = const Order()
          .add(bibimbap)
          .add(bibimbap.copyWith(extras: {Extra.chilli}));
      expect(order.lines, hasLength(2));
      expect(order.remove(bibimbap).lines.single.choices, 'Chilli oil');
    });

    test('writes prices with two decimals', () {
      expect(pounds(1205), '£12.05');
    });
  });

  testWidgets('shows only the chosen kind', (tester) async {
    await openOnPhone(tester, const FoodApp());
    await tester.tap(find.text('Pho'));
    await tester.pump();
    expect(find.text('Beef pho'), findsOneWidget);
    expect(find.text('Bibimbap'), findsNothing);
  });

  testWidgets('adds from the menu, then shows and empties the order', (
    tester,
  ) async {
    await openOnPhone(tester, const FoodApp());
    await tester.tap(find.text('Add').first);
    await tester.pumpAndSettle();
    expect(find.text('1 bowl'), findsOneWidget);
    await tester.tap(find.text('View order'));
    await tester.pumpAndSettle();
    expect(find.text('1 × Bibimbap'), findsOneWidget);
    await tester.tap(find.byTooltip('Remove Bibimbap'));
    await tester.pumpAndSettle();
    expect(find.text('Nothing here yet.'), findsOneWidget);
  });

  testWidgets('builds a bowl and adds it', (tester) async {
    await openOnPhone(tester, const FoodApp());
    await tester.tap(find.text('Bibimbap'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Large'));
    await tester.pump();
    await tester.tap(find.byTooltip('One more'));
    await tester.pump();
    await tester.ensureVisible(find.text('Soft egg'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Soft egg'));
    await tester.pumpAndSettle();
    expect(find.text('Add for £32.40'), findsOneWidget);
    await tester.tap(find.byTooltip('One fewer'));
    await tester.pump();
    await tester.tap(find.text('Add for £16.20'));
    await tester.pumpAndSettle();
    expect(find.text('1 bowl'), findsOneWidget);
    expect(find.text('£16.20'), findsOneWidget);
  });
}
