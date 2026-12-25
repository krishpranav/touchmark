import 'package:flutter_test/flutter_test.dart';
import 'package:touchmark_gallery/food/dish_screen.dart';
import 'package:touchmark_gallery/food/menu.dart';
import 'package:touchmark_gallery/food/menu_screen.dart';
import 'package:touchmark_gallery/food/order.dart';
import 'package:touchmark_gallery/styles/bold/bold.dart';

import '../styles/shots.dart';

void main() {
  final (light, dark) = (Bold.light(), Bold.dark());
  takeBoth(
    'bold-1',
    light: light,
    dark: dark,
    screen: () => MenuScreen(order: OrderStore()),
  );
  takeBoth(
    'bold-2',
    light: light,
    dark: dark,
    screen: () => DishScreen(dish: menu[1], order: OrderStore()),
    before: (tester) async {
      await tester.tap(find.textContaining('Large'));
      await tester.pump(const Duration(milliseconds: 300));
    },
  );
}
