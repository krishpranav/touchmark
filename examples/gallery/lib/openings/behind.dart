import 'package:material_ui/material_ui.dart';

import '../look/look.dart';
import '../look/parts.dart';

/// Behind: a figure as wide as the screen, with the thing standing in front.
///
/// Good for one thing and its one number: a price, a size, days left.
class Behind extends StatelessWidget {
  const Behind({required this.onAdd, super.key});

  final VoidCallback onAdd;

  static const _stage = .6; // of the screen's height

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final size = MediaQuery.sizeOf(context);
    final height = size.height * _stage;
    return Field(
      action: PinnedAction('Put in basket', onPressed: onAdd),
      children: [
        const SizedBox(height: 8),
        SizedBox(
          height: height,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: 14,
                right: 14,
                top: 0,
                child: Poster(
                  '£340',
                  label: '340 pounds',
                  style: look.figure.copyWith(color: look.accent),
                ),
              ),
              Positioned(
                left: size.width * .1,
                right: size.width * .02,
                bottom: 0,
                height: height * .79, // Tall enough to stand before the figure.
                child: const Cutout(
                  AssetImage('assets/objects/shell_chair.webp'),
                  label: 'Black shell chair with thin legs',
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(look.margin, 26, look.margin, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Shell chair',
                textScaler: headlineScaler(context),
                style: look.headline.copyWith(color: look.ink),
              ),
              const SizedBox(height: 6),
              Balanced(
                'Seat 44 cm high, wipes clean. Two left, with you on Friday.',
                style: look.body.copyWith(color: look.ink),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
