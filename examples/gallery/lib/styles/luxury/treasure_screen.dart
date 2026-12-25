import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../look/look.dart';
import '../../look/parts.dart';
import 'treasure.dart';

/// The thing of the day, rising from the button like a sun.
class TreasureScreen extends StatelessWidget {
  const TreasureScreen({
    required this.treasure,
    required this.onKeep,
    super.key,
  });

  final Treasure treasure;
  final VoidCallback onKeep;

  static const _width = 1.46; // Of the screen: it runs off both sides.

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final screen = MediaQuery.sizeOf(context);
    final width = math.min(screen.width * _width, screen.height * .7);
    return Field(
      action: PinnedAction('Keep in my cabinet', gap: 0, onPressed: onKeep),
      rest: ConstrainedBox(
        constraints: BoxConstraints(minHeight: screen.height * .4),
        child: Stack(
          clipBehavior: Clip.none, // The shadow falls outside.
          children: [
            Positioned(
              top: 0,
              left: (screen.width - width) / 2,
              width: width,
              child: Cutout(
                AssetImage(treasure.asset),
                label: 'Its back: a gold ground in rings of enamel and pearls',
                fall: 10,
                blur: 22,
              ),
            ),
          ],
        ),
      ),
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(look.margin, 16, look.margin, 26),
          child: Column(
            children: [
              Text(
                treasure.name,
                textAlign: TextAlign.center,
                textScaler: headlineScaler(context),
                style: look.headline.sized(60).copyWith(color: look.ink),
              ),
              const SizedBox(height: 14),
              for (final line in [treasure.material, treasure.made])
                Text(
                  line,
                  textAlign: TextAlign.center,
                  style: look.body.copyWith(color: look.ink),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
