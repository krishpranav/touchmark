import 'package:material_ui/material_ui.dart';

import 'larder.dart';
import 'menu.dart';
import 'menu_screen.dart';
import 'order.dart';

class FoodApp extends StatefulWidget {
  const FoodApp({super.key});

  @override
  State<FoodApp> createState() => _FoodAppState();
}

class _FoodAppState extends State<FoodApp> {
  final _order = OrderStore();

  /// Fetches every bowl up front, so none pops in while scrolling.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    for (final dish in menu) {
      precacheImage(AssetImage(dish.picture), context);
    }
  }

  @override
  void dispose() {
    _order.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Theme(
    data: Larder.theme,
    child: MenuScreen(order: _order),
  );
}
