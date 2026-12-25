import 'package:material_ui/material_ui.dart';

import '../../look/look.dart';
import '../../look/parts.dart';
import 'treasure.dart';

/// Two things on one shelf, drawn to the same scale: what no photograph of one
/// of them can tell.
class CompareScreen extends StatelessWidget {
  const CompareScreen({
    required this.left,
    required this.right,
    required this.onSwap,
    super.key,
  });

  final Treasure left;
  final Treasure right;
  final VoidCallback onSwap;

  static const _perCentimetre = .035; // Of the screen's height.

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final scale = MediaQuery.sizeOf(context).height * _perCentimetre;
    final isLarge = isTextLarge(context);
    Widget onShelf(Treasure thing) => SizedBox(
      height: thing.centimetres * scale,
      child: Cutout(
        AssetImage(thing.asset),
        label: thing.name,
        fall: 4,
        blur: 12,
        isStanding: true,
      ),
    );
    final words = [_Words(left), _Words(right)];
    return Field(
      action: PinnedAction('Compare another', onPressed: onSwap),
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(look.margin, 16, look.margin, 0),
          child: Text(
            'Side by side,\ntrue to size',
            textAlign: TextAlign.center,
            textScaler: headlineScaler(context),
            style: look.headline.copyWith(color: look.ink),
          ),
        ),
        const SizedBox(height: 44),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [onShelf(left), onShelf(right)],
        ),
        Divider(color: look.ink, thickness: 1, height: 1),
        const SizedBox(height: 18),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: look.margin),
          child: isLarge
              ? Column(spacing: 20, children: words)
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [for (final word in words) Expanded(child: word)],
                ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }
}

class _Words extends StatelessWidget {
  const _Words(this.thing);

  final Treasure thing;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    Widget line(String text, TextStyle style) => Text(
      text,
      textAlign: TextAlign.center,
      style: style.copyWith(color: look.ink),
    );
    return Column(
      children: [
        line('${thing.centimetres} cm', look.headline),
        const SizedBox(height: 6),
        line(thing.name, look.body),
        line(thing.made, look.body),
      ],
    );
  }
}
