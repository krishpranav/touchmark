import 'package:material_ui/material_ui.dart';

import '../styles/bold/bold.dart';
import '../styles/style_app.dart';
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
  Widget build(BuildContext context) => Dressed(
    light: Bold.light(),
    dark: Bold.dark(),
    child: MenuScreen(order: _order),
  );
}
