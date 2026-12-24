import 'package:material_ui/material_ui.dart';
import 'package:touchmark_flutter/preview.dart';
import 'package:touchmark_gallery/food/dish_screen.dart';
import 'package:touchmark_gallery/food/larder.dart';
import 'package:touchmark_gallery/food/menu.dart';
import 'package:touchmark_gallery/food/menu_screen.dart';
import 'package:touchmark_gallery/food/order.dart';

void main() {
  Widget inLarder(Widget screen) => MaterialApp(
    home: Theme(data: Larder.theme, child: screen),
  );

  previewTest(
    'food-menu',
    app: (_) => inLarder(MenuScreen(order: OrderStore())),
    states: {PreviewState.full},
  );
  previewTest(
    'food-dish',
    app: (_) => inLarder(DishScreen(dish: menu[1], order: OrderStore())),
    states: {PreviewState.full},
  );
}
