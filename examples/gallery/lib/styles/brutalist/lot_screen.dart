import 'package:material_ui/material_ui.dart';

import '../../look/look.dart';
import '../../look/parts.dart';
import 'lots.dart';
import 'slab.dart';

/// One thing, what it is, and what it costs. Nothing asks you to love it.
class LotScreen extends StatelessWidget {
  const LotScreen({required this.lot, required this.onBuy, super.key});

  final Lot lot;
  final VoidCallback onBuy;

  static const _share = .47; // Of the screen's height, for the thing.

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return Field(
      action: Slab('Buy', detail: '€${lot.euros}', onPressed: onBuy),
      rest: _Fact(lot.facts.last), // The table ends at the slab.
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: look.margin),
          child: Poster(lot.name),
        ),
        SizedBox(height: look.stroke * 4),
        Divider(color: look.ink),
        Container(
          height: MediaQuery.sizeOf(context).height * _share,
          // Its pale rim would be lost on concrete.
          color: look.isDark ? look.field : look.ink,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Image.asset(lot.asset, excludeFromSemantics: true),
        ),
        for (final fact in lot.facts.take(lot.facts.length - 1)) _Fact(fact),
      ],
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact(this.fact);

  final (String, String) fact;

  static const _firstColumn = .32; // Of the width.

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final side = BorderSide(color: look.ink, width: look.stroke);
    Widget cell(String text, {Border? border}) => Container(
      padding: EdgeInsets.fromLTRB(look.margin, 9, look.margin, 10),
      decoration: BoxDecoration(border: border),
      child: Text(text, style: look.body.copyWith(color: look.ink)),
    );
    final (name, value) = fact;
    return MergeSemantics(
      child: DecoratedBox(
        decoration: BoxDecoration(border: Border(top: side)),
        child: isTextLarge(context)
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [cell(name), cell(value)],
              )
            : IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      width: MediaQuery.sizeOf(context).width * _firstColumn,
                      child: cell(name, border: Border(right: side)),
                    ),
                    Expanded(child: cell(value)),
                  ],
                ),
              ),
      ),
    );
  }
}
