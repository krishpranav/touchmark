import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../look/parts.dart' show Balanced, headlineScaler, isTextLarge;
import '../look/look.dart';
import 'bowl.dart';
import 'menu.dart';
import 'order.dart';

/// One bowl, larger than the screen, and how you want it.
class DishScreen extends StatefulWidget {
  const DishScreen({super.key, required this.dish, required this.order});

  final Dish dish;
  final OrderStore order;

  @override
  State<DishScreen> createState() => _DishScreenState();
}

class _DishScreenState extends State<DishScreen> {
  final _scroll = ScrollController();
  late OrderLine _line = OrderLine(dish: widget.dish);

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _change(OrderLine line) {
    HapticFeedback.selectionClick();
    setState(() => _line = line);
  }

  void _add() {
    HapticFeedback.mediumImpact();
    widget.order.add(_line);
    Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return AnnotatedRegion(
      value: SystemUiOverlayStyle.light.copyWith(
        systemNavigationBarIconBrightness: look.isDark
            ? Brightness.light
            : Brightness.dark,
      ),
      child: Scaffold(
        body: Column(
          children: [
            Expanded(
              child: Stack(
                children: [
                  ListView(
                    controller: _scroll,
                    padding: EdgeInsets.zero,
                    children: [
                      _BigBowl(dish: widget.dish, scroll: _scroll),
                      _Details(line: _line, onChange: _change),
                    ],
                  ),
                  const Positioned.fill(bottom: null, child: _ClockShade()),
                  Positioned(
                    left: 12,
                    top: MediaQuery.paddingOf(context).top + 2,
                    child: IconButton.filled(
                      style: IconButton.styleFrom(
                        backgroundColor: look.raised,
                        foregroundColor: look.ink,
                      ),
                      tooltip: 'Back to the menu',
                      onPressed: () => Navigator.of(context).maybePop(),
                      icon: const Icon(Icons.arrow_back_rounded),
                    ),
                  ),
                ],
              ),
            ),
            // Stays on screen, so it leaves the room to what scrolls.
            MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.4,
              child: _AddRow(line: _line, onChange: _change, onAdd: _add),
            ),
          ],
        ),
      ),
    );
  }
}

/// A little shade behind the clock, so it reads on any food.
class _ClockShade extends StatelessWidget {
  const _ClockShade();

  static const _least = 64.0;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final shade = look.isDark ? look.field : look.ink;
    return IgnorePointer(
      child: Container(
        height: math.max(_least, MediaQuery.paddingOf(context).top * 1.7),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [shade.withValues(alpha: .72), shade.withValues(alpha: 0)],
          ),
        ),
      ),
    );
  }
}

/// The rim runs off three sides of the screen. The bowl turns as you scroll.
class _BigBowl extends StatelessWidget {
  const _BigBowl({required this.dish, required this.scroll});

  static const _widest = 1.42; // of the screen's width
  static const _tallest = .66; // of its height, so short phones show choices
  static const _above = .355; // of the diameter, past the top edge
  static const _aboveLargeText = .56;
  static const _turn = math.pi / 1400; // per point scrolled

  final Dish dish;
  final ScrollController scroll;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final diameter = math.min(
        box.maxWidth * _widest,
        MediaQuery.sizeOf(context).height * _tallest,
      );
      final above = isTextLarge(context) ? _aboveLargeText : _above;
      return SizedBox(
        height: diameter * (1 - above) + 22,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              top: -diameter * above,
              left: (box.maxWidth - diameter) / 2,
              child: AnimatedBuilder(
                animation: scroll,
                builder: (context, child) => Transform.rotate(
                  angle: MediaQuery.disableAnimationsOf(context)
                      ? 0
                      : (scroll.hasClients ? scroll.offset : 0) * _turn,
                  child: child,
                ),
                child: Bowl(dish: dish, diameter: diameter),
              ),
            ),
          ],
        ),
      );
    },
  );
}

class _Details extends StatelessWidget {
  const _Details({required this.line, required this.onChange});

  final OrderLine line;
  final ValueChanged<OrderLine> onChange;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(look.margin, 0, look.margin, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            line.dish.name,
            textScaler: headlineScaler(context),
            style: look.headline.sized(50),
          ),
          const SizedBox(height: 8),
          Balanced(
            line.dish.inside,
            style: look.body.copyWith(color: look.soft),
          ),
          const SizedBox(height: 18),
          Flex(
            direction: isTextLarge(context) ? Axis.vertical : Axis.horizontal,
            mainAxisSize: MainAxisSize.min,
            spacing: 10,
            children: [
              for (final size in BowlSize.values)
                Flexible(
                  child: SizedBox(
                    width: double.infinity,
                    child: _SizeChoice(
                      dish: line.dish,
                      size: size,
                      isSelected: size == line.size,
                      onTap: () => onChange(line.copyWith(size: size)),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 20),
          for (final extra in Extra.values)
            _ExtraRow(
              extra: extra,
              isSelected: line.extras.contains(extra),
              onTap: () => onChange(
                line.copyWith(
                  extras: line.extras.contains(extra)
                      ? line.extras.difference({extra})
                      : {...line.extras, extra},
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _SizeChoice extends StatelessWidget {
  const _SizeChoice({
    required this.dish,
    required this.size,
    required this.isSelected,
    required this.onTap,
  });

  final Dish dish;
  final BowlSize size;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final color = isSelected ? look.onFill : look.ink;
    return Semantics(
      inMutuallyExclusiveGroup: true,
      selected: isSelected,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          backgroundColor: isSelected ? look.fill : null,
          foregroundColor: color,
          textStyle: look.button,
          minimumSize: Size(0, look.controlHeight),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          side: BorderSide(color: look.ink, width: 2),
          shape: look.shape,
        ),
        onPressed: onTap,
        child: Text.rich(
          textAlign: TextAlign.center,
          TextSpan(
            text: '${size.label}  ',
            children: [
              TextSpan(
                text: pounds(dish.pence + size.extraPence),
                style: look.body.copyWith(color: color, height: null),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ExtraRow extends StatelessWidget {
  const _ExtraRow({
    required this.extra,
    required this.isSelected,
    required this.onTap,
  });

  final Extra extra;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return MergeSemantics(
      child: Semantics(
        checked: isSelected,
        child: InkWell(
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 52),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: look.line)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    spacing: 12,
                    children: [
                      Text(extra.label, style: look.body),
                      Text(
                        '+${pounds(extra.pence)}',
                        style: look.body.copyWith(color: look.soft),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                _Tick(isOn: isSelected),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Tick extends StatelessWidget {
  const _Tick({required this.isOn});

  final bool isOn;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 140),
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        color: isOn ? look.ink : look.ink.withValues(alpha: 0),
        border: Border.all(color: look.ink, width: 2),
        borderRadius: BorderRadius.circular(9),
      ),
      child: isOn
          ? Icon(Icons.check_rounded, size: 20, color: look.field)
          : null,
    );
  }
}

class _AddRow extends StatelessWidget {
  const _AddRow({
    required this.line,
    required this.onChange,
    required this.onAdd,
  });

  static const _most = 9;

  final OrderLine line;
  final ValueChanged<OrderLine> onChange;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: look.field,
        border: Border(top: BorderSide(color: look.line)),
      ),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.only(bottom: 14),
        child: Padding(
          padding: EdgeInsets.fromLTRB(10, 12, look.margin, 0),
          child: Row(
            children: [
              IconButton(
                tooltip: 'One fewer',
                onPressed: line.quantity > 1
                    ? () => onChange(line.copyWith(quantity: line.quantity - 1))
                    : null,
                icon: const Icon(Icons.remove_rounded),
              ),
              Semantics(
                liveRegion: true,
                child: SizedBox(
                  width: 26 * MediaQuery.textScalerOf(context).scale(1),
                  child: Text(
                    '${line.quantity}',
                    textAlign: TextAlign.center,
                    style: look.title,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'One more',
                onPressed: line.quantity < _most
                    ? () => onChange(line.copyWith(quantity: line.quantity + 1))
                    : null,
                icon: const Icon(Icons.add_rounded),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(58),
                  ),
                  onPressed: onAdd,
                  child: Text(
                    'Add for ${pounds(line.pence)}',
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
