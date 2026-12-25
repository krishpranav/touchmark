import 'package:material_ui/material_ui.dart';

import '../look/parts.dart' show shadeOf;
import '../look/look.dart';
import 'menu.dart';

/// A bowl seen from straight above, cut out along its rim.
class Bowl extends StatelessWidget {
  const Bowl({super.key, required this.dish, required this.diameter});

  final Dish dish;
  final double diameter;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return Hero(
      tag: dish.id,
      child: Container(
        width: diameter,
        height: diameter,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: look.raised,
          boxShadow: [
            BoxShadow(
              color: shadeOf(look.field).withValues(alpha: .42),
              blurRadius: diameter * .11,
              offset: Offset(0, diameter * .06),
            ),
            BoxShadow(
              color: shadeOf(look.field).withValues(alpha: .38),
              blurRadius: diameter * .025,
              offset: Offset(0, diameter * .012),
            ),
          ],
        ),
        child: ClipOval(
          child: Image.asset(
            dish.picture,
            fit: BoxFit.cover,
            filterQuality: FilterQuality.medium,
            semanticLabel: dish.name,
            errorBuilder: (_, _, _) => ColoredBox(color: look.ink),
          ),
        ),
      ),
    );
  }
}
