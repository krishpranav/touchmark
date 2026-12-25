import 'package:material_ui/material_ui.dart';

import '../../look/look.dart';
import '../../look/parts.dart';

/// The button as a slab: from edge to edge, down to the end of the glass.
class Slab extends StatelessWidget {
  const Slab(this.label, {required this.onPressed, this.detail, super.key});

  final String label;

  /// On the right: a price, or a count.
  final String? detail;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final bottom = MediaQuery.paddingOf(context).bottom;
    Widget word(String text) => Text(
      text,
      textScaler: headlineScaler(context, most: 1.1),
      style: look.headline.copyWith(color: look.onSignal),
    );
    return Material(
      color: look.signal,
      shape: Border(
        top: BorderSide(color: look.onSignal, width: look.stroke),
      ),
      child: InkWell(
        onTap: onPressed,
        child: Semantics(
          button: true,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              look.margin,
              18,
              look.margin,
              18 + bottom * .6,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [word(label), if (detail != null) word(detail!)],
            ),
          ),
        ),
      ),
    );
  }
}
