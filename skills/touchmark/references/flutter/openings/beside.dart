import 'package:material_ui/material_ui.dart';

import 'parts.dart';

/// Beside: an amount and what it is made of, with a tall thing standing next
/// to the list.
///
/// Good for money, energy, doses or time that adds up from three to five
/// parts. The thing is what the amount is for.
class Beside extends StatelessWidget {
  const Beside({required this.onLimit, super.key});

  final VoidCallback onLimit;

  static const _field = Color(0xFF9FE8C9);
  static const _ink = Color(0xFF04291D);
  static const _shadow = Color(0x992B8A67);

  static const _uses = [
    ('Heating', 1.94),
    ('Oven', .87),
    ('Fridge', .52),
    ('Lights', .29),
  ];

  static const _lampShape = 373 / 938; // width by height
  static const _pole = 58.0; // what the lamp's pole needs at the right
  static const _least = 390.0; // or the lamp's head meets the list

  @override
  Widget build(BuildContext context) {
    final isLarge = isTextLarge(context);
    final total = _uses.fold(0.0, (sum, use) => sum + use.$2);
    const lamp = AspectRatio(
      aspectRatio: _lampShape,
      child: Cutout(
        AssetImage('assets/objects/floor_lamp.webp'),
        shadow: _shadow,
        fall: 8,
        blur: 12,
      ),
    );
    const list = Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: _Uses(_uses),
    );
    return Field(
      color: _field,
      action: PinnedAction(
        'Set a limit for tomorrow',
        field: _field,
        fill: _ink,
        ink: _field,
        gap: isLarge ? 12 : 0, // The lamp stands on the button.
        style: _words(19, FontWeight.w800),
        onPressed: onLimit,
      ),
      rest: isLarge
          ? null
          : ConstrainedBox(
              constraints: const BoxConstraints(minHeight: _least),
              child: const Stack(
                alignment: Alignment.bottomLeft,
                children: [
                  Positioned(top: 0, bottom: 0, right: 26, child: lamp),
                  Padding(
                    padding: EdgeInsets.only(right: _pole),
                    child: list,
                  ),
                ],
              ),
            ),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 20, 0),
          child: Poster(
            _pounds(total),
            style: _words(
              170,
              FontWeight.w800,
            ).copyWith(height: .98, letterSpacing: -4),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            'of electricity today',
            textScaler: headlineScaler(context),
            style: _words(28, FontWeight.w800),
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
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (name, cost) in uses)
        DecoratedBox(
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(color: Beside._ink.withValues(alpha: .3)),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: MergeSemantics(
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: 12,
                children: [
                  Text(name, style: _words(20, FontWeight.w600)),
                  Text(_pounds(cost), style: _words(20, FontWeight.w800)),
                ],
              ),
            ),
          ),
        ),
    ],
  );
}

String _pounds(double amount) => '£${amount.toStringAsFixed(2)}';

TextStyle _words(double size, FontWeight weight) => TextStyle(
  fontFamily: 'FunnelDisplay',
  fontSize: size,
  fontWeight: weight,
  height: size > 24 ? 1.1 : 1.3,
  letterSpacing: size > 24 ? -.6 : 0,
  fontFeatures: const [FontFeature.tabularFigures()],
  color: Beside._ink,
);
