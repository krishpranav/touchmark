import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../look/look.dart';
import '../look/parts.dart';

/// Beside: an amount and what it is made of, with a tall thing standing next
/// to the list.
///
/// Good for money, energy, doses or time that adds up from three to five
/// parts. The thing is what the amount is for.
class Beside extends StatelessWidget {
  const Beside({required this.onLimit, super.key});

  final VoidCallback onLimit;

  static const _uses = [
    ('Heating', 1.94),
    ('Oven', .87),
    ('Fridge', .52),
    ('Lights', .29),
  ];

  static const _lampShape = 373 / 938; // width by height
  static const _pole = 32.0; // what the lamp's pole needs beside the list
  static const _inset = 12.0; // the least from the button's end to the pole
  static const _least = 390.0; // or the lamp's head meets the list
  static const _tallest = 480.0; // or its photo turns soft

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final isLarge = isTextLarge(context);
    final total = _uses.fold(0.0, (sum, use) => sum + use.$2);
    const lamp = AspectRatio(
      aspectRatio: _lampShape,
      child: Cutout(
        AssetImage('assets/objects/floor_lamp.webp'),
        fall: 8,
        blur: 12,
        isStanding: true,
      ),
    );
    // On the flat part of the button, clear of its rounded corner.
    final lampRight = look.margin + math.max(look.radius, _inset);
    final list = Padding(
      padding: EdgeInsets.fromLTRB(look.margin, 0, look.margin, 24),
      child: const _Uses(_uses),
    );
    return Field(
      action: PinnedAction(
        'Set a limit for tomorrow',
        gap: isLarge ? 12 : 0, // The lamp stands on the button.
        onPressed: onLimit,
      ),
      rest: isLarge
          ? null
          : ConstrainedBox(
              constraints: const BoxConstraints(minHeight: _least),
              child: Stack(
                alignment: Alignment.bottomLeft,
                children: [
                  Positioned(
                    top: 0,
                    bottom: 0,
                    right: lampRight,
                    child: Align(
                      alignment: Alignment.bottomRight,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxHeight: _tallest),
                        child: lamp,
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.only(right: lampRight + _pole),
                    child: list,
                  ),
                ],
              ),
            ),
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(look.margin, 6, look.margin, 0),
          child: Poster(_pounds(total)),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: look.margin),
          child: Text(
            'of electricity today',
            textScaler: headlineScaler(context),
            style: look.title.copyWith(color: look.ink),
          ),
        ),
        if (isLarge) ...[
          const SizedBox(height: 20),
          const Center(child: SizedBox(height: 260, child: lamp)),
          list,
        ],
      ],
    );
  }
}

class _Uses extends StatelessWidget {
  const _Uses(this.uses);

  final List<(String, double)> uses;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final style = look.body.copyWith(
      color: look.ink,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (name, cost) in uses)
          DecoratedBox(
            decoration: BoxDecoration(border: Border(top: look.rule)),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: MergeSemantics(
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  spacing: 12,
                  children: [
                    Text(name, style: style),
                    Text(_pounds(cost), style: style),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

String _pounds(double amount) => '£${amount.toStringAsFixed(2)}';
