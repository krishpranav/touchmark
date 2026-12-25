import 'package:material_ui/material_ui.dart';

import '../../look/look.dart';
import '../../look/parts.dart';
import 'diner.dart';
import 'retro.dart';

/// Lunch stands on the stripes, and the stripes are the menu.
class DinerScreen extends StatefulWidget {
  const DinerScreen({
    required this.onOrder,
    this.picked = const {0},
    super.key,
  });

  /// Gets the sum in cents.
  final ValueChanged<int> onOrder;

  /// What is chosen at first, by its place on the menu.
  final Set<int> picked;

  @override
  State<DinerScreen> createState() => _DinerScreenState();
}

class _DinerScreenState extends State<DinerScreen> {
  static const _sink = 4.0; // The stripe hides where the photo ends.

  late Set<int> _picked = widget.picked;

  int get _sum =>
      _picked.fold(0, (sum, index) => sum + Burger.menu[index].cents);

  void _toggle(int index) => setState(
    () => _picked = _picked.contains(index)
        ? _picked.difference({index})
        : _picked.union({index}),
  );

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final (fill, ink) = (Retro.mustard, Retro.brown);
    return Field(
      top: look.field,
      color: Retro.brown,
      action: PinnedAction(
        _picked.isEmpty ? 'Pick a burger' : 'Order for ${dollars(_sum)}',
        field: Retro.brown,
        fill: fill,
        ink: ink,
        gap: 16,
        onPressed: _picked.isEmpty ? null : () => widget.onOrder(_sum),
      ),
      children: [
        ColoredBox(
          color: look.field,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(look.margin, 4, look.margin, 0),
                child: Poster(
                  'Burgers',
                  style: look.figure.copyWith(color: look.ink),
                ),
              ),
              SizedBox(
                height: MediaQuery.sizeOf(context).height * .325,
                child: Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.bottomCenter,
                  children: const [
                    Positioned(
                      top: 0,
                      bottom: -_sink,
                      child: Cutout(
                        AssetImage('assets/objects/burger_meal.webp'),
                        label: 'A burger, fries and a jar of juice',
                        isStanding: true,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        for (final (index, burger) in Burger.menu.indexed)
          _Stripe(
            burger,
            pair: look.pairAt(index),
            isPicked: _picked.contains(index),
            onTap: () => _toggle(index),
          ),
      ],
    );
  }
}

class _Stripe extends StatelessWidget {
  const _Stripe(
    this.burger, {
    required this.pair,
    required this.isPicked,
    required this.onTap,
  });

  final Burger burger;
  final Pair pair;
  final bool isPicked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          burger.name,
          textScaler: headlineScaler(context),
          style: look.title.sized(27).copyWith(color: pair.ink),
        ),
        Text(burger.detail, style: look.label.copyWith(color: pair.ink)),
      ],
    );
    final price = Text(
      isTextLarge(context) && isPicked
          ? '${dollars(burger.cents)}, picked'
          : dollars(burger.cents),
      style: look.body.copyWith(color: pair.ink),
    );
    return Semantics(
      button: true,
      checked: isPicked,
      child: Material(
        color: pair.field,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.fromLTRB(look.margin, 13, look.margin, 15),
            child: isTextLarge(context)
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [words, price],
                  )
                : Row(
                    children: [
                      Expanded(child: words),
                      const SizedBox(width: 12),
                      price,
                      const SizedBox(width: 14),
                      _Tick(isOn: isPicked, pair: pair),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

/// A round box to tick, in the two colors of its stripe.
class _Tick extends StatelessWidget {
  const _Tick({required this.isOn, required this.pair});

  final bool isOn;
  final Pair pair;

  static const _size = 32.0;

  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: const Duration(milliseconds: 140),
    width: _size,
    height: _size,
    decoration: BoxDecoration(
      color: isOn ? pair.ink : pair.field,
      shape: BoxShape.circle,
      border: Border.all(color: pair.ink, width: 2.5),
    ),
    child: isOn ? Icon(Icons.check_rounded, size: 22, color: pair.field) : null,
  );
}
