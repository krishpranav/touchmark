import 'package:material_ui/material_ui.dart';

import '../../look/look.dart';
import '../../look/parts.dart';
import 'lots.dart';
import 'slab.dart';

/// Everything on sale, in cells as large as the things deserve.
class WallScreen extends StatelessWidget {
  const WallScreen({required this.onOpen, required this.onSell, super.key});

  final ValueChanged<Lot> onOpen;
  final VoidCallback onSell;

  static const _share = .3; // Of the screen's height, for a wide cell.

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    // Black things need a pale wall, so the wall stays lit by night.
    final wall = look.isDark
        ? Pair(look.ink, look.field)
        : Pair(look.field, look.ink);
    final lit = look.isDark ? wall : Pair(look.raised, look.ink);
    Widget cell(Lot lot, Pair pair) =>
        _Cell(lot, pair: pair, onTap: () => onOpen(lot));
    Widget wide(Lot lot, Pair pair) => SizedBox(
      height: MediaQuery.sizeOf(context).height * _share,
      child: cell(lot, pair),
    );
    return Field(
      action: Slab('Sell yours', onPressed: onSell),
      rest: isTextLarge(context)
          ? null
          : Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(flex: 9, child: cell(Lot.typewriter, wall)),
                VerticalDivider(
                  color: wall.ink,
                  width: look.stroke,
                  thickness: look.stroke,
                ),
                Expanded(flex: 11, child: cell(Lot.camera, wall)),
              ],
            ),
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(look.margin, 0, look.margin, 12),
          child: const Poster('Hall 4'),
        ),
        wide(Lot.bicycle, lit),
        if (isTextLarge(context)) ...[
          wide(Lot.typewriter, wall),
          wide(Lot.camera, wall),
        ],
      ],
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell(this.lot, {required this.pair, required this.onTap});

  final Lot lot;
  final Pair pair;
  final VoidCallback onTap;

  static const _least = 96.0; // The thing never gets smaller than this.

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return Semantics(
      button: true,
      label: '${lot.name}, ${lot.euros} euros',
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: pair.field,
        shape: Border(
          top: BorderSide(color: pair.ink, width: look.stroke),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.fromLTRB(look.margin, 16, look.margin, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: _least),
                    // Takes the room there is instead of asking for its own.
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: Image.asset(
                            lot.asset,
                            fit: BoxFit.contain,
                            excludeFromSemantics: true,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  '€${lot.euros}',
                  textScaler: headlineScaler(context),
                  style: look.headline.copyWith(color: pair.ink),
                ),
                Text(lot.name, style: look.body.copyWith(color: pair.ink)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
