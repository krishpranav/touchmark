import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../look/parts.dart' show Balanced, headlineScaler, isTextLarge;
import 'bowl.dart';
import 'dish_screen.dart';
import 'larder.dart';
import 'menu.dart';
import 'order.dart';
import 'order_sheet.dart';

/// The menu: tonight's first bowl at full size, the others below it.
class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key, required this.order});

  final OrderStore order;

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  Kind? _kind;

  void _add(Dish dish) {
    HapticFeedback.lightImpact();
    widget.order.add(OrderLine(dish: dish));
  }

  void _open(Dish dish) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => Theme(
        data: Larder.theme,
        child: DishScreen(dish: dish, order: widget.order),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final dishes = [
      for (final dish in menu)
        if (_kind == null || dish.kind == _kind) dish,
    ];
    return AnnotatedRegion(
      value: SystemUiOverlayStyle.dark.copyWith(
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        body: Stack(
          fit: StackFit.expand,
          children: [
            ListView(
              clipBehavior: Clip.none,
              padding: EdgeInsets.only(
                top: MediaQuery.paddingOf(context).top,
                bottom: 120,
              ),
              children: [
                const _Address(),
                _Kinds(
                  selected: _kind,
                  onSelect: (kind) => setState(() => _kind = kind),
                ),
                for (final (index, dish) in dishes.indexed)
                  index == 0 || isTextLarge(context)
                      ? _FirstDish(
                          key: ValueKey(dish.id),
                          dish: dish,
                          onAdd: () => _add(dish),
                          onOpen: () => _open(dish),
                        )
                      : _DishBand(
                          key: ValueKey(dish.id),
                          dish: dish,
                          onAdd: () => _add(dish),
                          onOpen: () => _open(dish),
                        ),
              ],
            ),
            // Keeps the clock readable while the menu slides under it.
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: MediaQuery.paddingOf(context).top,
              child: const ColoredBox(color: Larder.yolk),
            ),
            Positioned.fill(
              top: null,
              child: MediaQuery.withClampedTextScaling(
                maxScaleFactor: 1.3,
                child: OrderBar(order: widget.order),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Address extends StatelessWidget {
  const _Address();

  @override
  Widget build(BuildContext context) {
    const place = Text('14 Mill Lane', style: Larder.title);
    const wait = Text('25 to 35 min', style: Larder.body);
    return Padding(
      padding: const EdgeInsets.fromLTRB(Larder.margin, 6, Larder.margin, 0),
      child: isTextLarge(context)
          ? const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [place, wait],
            )
          : const Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [place, wait],
            ),
    );
  }
}

class _Kinds extends StatelessWidget {
  const _Kinds({required this.selected, required this.onSelect});

  final Kind? selected;
  final ValueChanged<Kind?> onSelect;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    padding: const EdgeInsets.symmetric(horizontal: Larder.margin - 10),
    child: Row(
      children: [
        for (final kind in <Kind?>[null, ...Kind.values])
          Semantics(
            selected: kind == selected,
            button: true,
            child: InkWell(
              onTap: () => onSelect(kind),
              borderRadius: BorderRadius.circular(Larder.radius),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 12,
                ),
                child: Container(
                  padding: const EdgeInsets.only(bottom: 3),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        width: 3,
                        color: kind == selected
                            ? Larder.ink
                            : Larder.ink.withValues(alpha: 0),
                      ),
                    ),
                  ),
                  child: Text(
                    kind?.label ?? 'Everything',
                    textScaler: headlineScaler(context),
                    style: Larder.title.copyWith(
                      color: kind == selected ? Larder.ink : Larder.inkSoft,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

/// The first dish: its name across the screen, the bowl right under it.
class _FirstDish extends StatelessWidget {
  const _FirstDish({
    super.key,
    required this.dish,
    required this.onAdd,
    required this.onOpen,
  });

  static const _bowlTop = .93; // of the name's height

  final Dish dish;
  final VoidCallback onAdd;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final nameHeight = box.maxWidth * .2;
      final diameter = box.maxWidth * .97;
      final top = nameHeight * _bowlTop;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GestureDetector(
            onTap: onOpen,
            child: SizedBox(
              height: top + diameter,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    left: Larder.margin - 3,
                    right: Larder.margin,
                    height: nameHeight,
                    child: FittedBox(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        dish.name,
                        style: Larder.name.copyWith(letterSpacing: -1.6),
                        textScaler: TextScaler.noScaling,
                      ),
                    ),
                  ),
                  Positioned(
                    top: top,
                    left: box.maxWidth * .15,
                    child: Bowl(dish: dish, diameter: diameter),
                  ),
                  Positioned(
                    left: Larder.margin,
                    bottom: 0,
                    child: Text(
                      pounds(dish.pence),
                      textScaler: headlineScaler(context),
                      style: Larder.name.copyWith(fontSize: 26),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              Larder.margin,
              10,
              Larder.margin,
              30,
            ),
            child: Flex(
              direction: isTextLarge(context) ? Axis.vertical : Axis.horizontal,
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: isTextLarge(context)
                  ? CrossAxisAlignment.start
                  : CrossAxisAlignment.center,
              spacing: 20,
              children: [
                Flexible(
                  fit: isTextLarge(context) ? FlexFit.loose : FlexFit.tight,
                  child: Balanced(dish.inside, style: Larder.body),
                ),
                _AddButton(dish: dish, onAdd: onAdd),
              ],
            ),
          ),
        ],
      );
    },
  );
}

/// Every other dish: words on the left, half a bowl coming in from the right.
class _DishBand extends StatelessWidget {
  const _DishBand({
    super.key,
    required this.dish,
    required this.onAdd,
    required this.onOpen,
  });

  static const _bowlShare = .66; // of the width
  static const _bleed = .17;

  final Dish dish;
  final VoidCallback onAdd;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final diameter = box.maxWidth * _bowlShare;
      final wordsWidth =
          box.maxWidth * (1 - _bowlShare + _bleed) - Larder.margin - 14;
      return GestureDetector(
        onTap: onOpen,
        behavior: HitTestBehavior.opaque,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.centerLeft,
          children: [
            Positioned(
              right: -box.maxWidth * _bleed,
              child: Bowl(dish: dish, diameter: diameter),
            ),
            ConstrainedBox(
              constraints: BoxConstraints(minHeight: diameter + 14),
              child: Padding(
                padding: const EdgeInsets.only(left: Larder.margin),
                child: SizedBox(
                  width: wordsWidth,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        dish.name,
                        style: Larder.name,
                        textScaler: headlineScaler(context),
                      ),
                      const SizedBox(height: 8),
                      Balanced(dish.inside, style: Larder.body),
                      const SizedBox(height: 14),
                      Text(pounds(dish.pence), style: Larder.title),
                      const SizedBox(height: 12),
                      _AddButton(dish: dish, onAdd: onAdd, isQuiet: true),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}

class _AddButton extends StatelessWidget {
  const _AddButton({
    required this.dish,
    required this.onAdd,
    this.isQuiet = false,
  });

  final Dish dish;
  final VoidCallback onAdd;

  /// Only the first dish gets the full ink.
  final bool isQuiet;

  @override
  Widget build(BuildContext context) {
    final label = Text('Add', semanticsLabel: 'Add ${dish.name}');
    return isQuiet
        ? OutlinedButton(onPressed: onAdd, child: label)
        : FilledButton(onPressed: onAdd, child: label);
  }
}
