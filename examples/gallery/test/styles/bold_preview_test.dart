import 'package:touchmark_gallery/food/dish_screen.dart';
import 'package:touchmark_gallery/food/menu.dart';
import 'package:touchmark_gallery/food/menu_screen.dart';
import 'package:touchmark_gallery/food/order.dart';
import 'package:touchmark_gallery/styles/bold/bold.dart';

import 'style_preview.dart';

void main() {
  final looks = (light: Bold.light(), dark: Bold.dark());
  previewStyle('bold-menu', looks, MenuScreen(order: OrderStore()));
  previewStyle(
    'bold-dish',
    looks,
    DishScreen(dish: menu[1], order: OrderStore()),
  );
  previewParts('bold', looks);
}
