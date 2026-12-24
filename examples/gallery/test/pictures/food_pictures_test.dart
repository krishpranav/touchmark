import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:touchmark_gallery/food/dish_screen.dart';
import 'package:touchmark_gallery/food/larder.dart';
import 'package:touchmark_gallery/food/menu.dart';
import 'package:touchmark_gallery/food/menu_screen.dart';
import 'package:touchmark_gallery/food/order.dart';

import 'phone.dart';

Widget _inLarder(Widget screen) => Theme(data: Larder.theme, child: screen);

void main() {
  testWidgets('menu', (tester) async {
    await takePicture(
      tester,
      'food-1-menu',
      _inLarder(MenuScreen(order: OrderStore())),
    );
  });

  testWidgets('menu, further down', (tester) async {
    await takePicture(
      tester,
      'food-1b-menu-scrolled',
      _inLarder(
        MenuScreen(order: OrderStore(Order([OrderLine(dish: menu[0])]))),
      ),
      before: (tester) async {
        await tester.drag(find.byType(ListView), const Offset(0, -640));
        await tester.pump();
      },
    );
  });

  testWidgets('dish', (tester) async {
    await takePicture(
      tester,
      'food-2-dish',
      _inLarder(DishScreen(dish: menu[1], order: OrderStore())),
      before: (tester) async {
        await tester.tap(find.textContaining('Large'));
        await tester.pump(const Duration(milliseconds: 300));
      },
    );
  });
}
