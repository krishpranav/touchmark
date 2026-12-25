import 'package:material_ui/material_ui.dart';

import '../../look/look.dart';
import '../../look/parts.dart';

/// How the cat is, on a sheet that the cat is lying on.
class CatScreen extends StatelessWidget {
  const CatScreen({required this.onFeed, super.key});

  final VoidCallback onFeed;

  static const _cat = .93; // Of the screen's width.
  static const _shape = 572 / 1001; // The photo's height by its width.
  static const _sink = 15.0; // The sheet hides where the photo ends.

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final width = MediaQuery.sizeOf(context).width * _cat;
    return Field(
      top: look.field,
      color: look.raised,
      action: PinnedAction(
        'Give Miso a meal',
        field: look.raised,
        onPressed: onFeed,
      ),
      children: [
        ColoredBox(
          color: look.field,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(look.margin, 20, look.margin, 32),
                child: Balanced(
                  'Miso is full until six',
                  scaler: headlineScaler(context),
                  style: look.headline.sized(48).copyWith(color: look.ink),
                ),
              ),
              Stack(
                clipBehavior: Clip.none,
                children: [
                  SizedBox(
                    height: width * _shape + look.radius,
                    width: double.infinity,
                  ),
                  Positioned(
                    right: 0, // The photo ends on this side.
                    width: width,
                    child: const Cutout(
                      AssetImage('assets/objects/grey_cat.webp'),
                      isStanding: true,
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: -1,
                    height: look.radius + _sink,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: look.raised,
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(look.radius),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const _Need('Next meal', '18:00', 'Salmon, 45 g'),
        const _Need('Water', '210 ml', 'Refilled at noon'),
        const _Need('Brush', 'Monday', 'Four days ago'),
      ],
    );
  }
}

class _Need extends StatelessWidget {
  const _Need(this.name, this.value, this.detail);

  final String name;
  final String value;
  final String detail;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(name, style: look.title.copyWith(color: look.ink)),
        Text(detail, style: look.label.copyWith(color: look.soft)),
      ],
    );
    final number = Text(value, style: look.title.copyWith(color: look.ink));
    return MergeSemantics(
      child: Padding(
        padding: EdgeInsets.fromLTRB(look.margin + 4, 12, look.margin + 4, 18),
        child: isTextLarge(context)
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [words, number],
              )
            : Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: words),
                  number,
                ],
              ),
      ),
    );
  }
}
