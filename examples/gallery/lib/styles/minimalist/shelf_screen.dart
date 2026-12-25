import 'package:material_ui/material_ui.dart';

import '../../look/look.dart';
import '../../look/parts.dart';
import 'minimalist.dart';
import 'tea.dart';

/// The first screen: which tea. The chosen name is black, the others step back.
class ShelfScreen extends StatefulWidget {
  const ShelfScreen({required this.onSteep, super.key});

  final ValueChanged<Tea> onSteep;

  @override
  State<ShelfScreen> createState() => _ShelfScreenState();
}

class _ShelfScreenState extends State<ShelfScreen> {
  var _chosen = Tea.shelf.first;

  @override
  Widget build(BuildContext context) => Field(
    action: PinnedAction(
      'Steep ${_chosen.name}',
      gap: 0,
      onPressed: () => widget.onSteep(_chosen),
    ),
    rest: Teapot(note: 'Heat the water\nto ${_chosen.degrees}°'),
    children: [
      const SizedBox(height: 14),
      for (final tea in Tea.shelf)
        _Name(
          tea,
          isChosen: tea == _chosen,
          onTap: () => setState(() => _chosen = tea),
        ),
    ],
  );
}

class _Name extends StatelessWidget {
  const _Name(this.tea, {required this.isChosen, required this.onTap});

  final Tea tea;
  final bool isChosen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final scaler = headlineScaler(context);
    return Semantics(
      container: true,
      selected: isChosen,
      button: true,
      label: '${tea.name}, ${spokenTime(tea.steep)}',
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: look.margin, vertical: 2),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 160),
                  style: look.headline.copyWith(
                    color: isChosen ? look.ink : Minimalist.unchosen(look),
                  ),
                  child: Text(tea.name, textScaler: scaler),
                ),
              ),
              if (isChosen)
                Text(
                  clockOf(tea.steep),
                  textScaler: scaler,
                  style: look.headline.copyWith(color: look.ink),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The pot, standing on the button, and a line beside it.
class Teapot extends StatelessWidget {
  const Teapot({this.note = '', super.key});

  final String note;

  static const width = 296.0;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final words = Text(note, style: look.body.copyWith(color: look.ink));
    final pot = Image.asset(
      'assets/objects/teapot.webp',
      width: isTextLarge(context) ? width * .6 : width,
      filterQuality: FilterQuality.medium,
      excludeFromSemantics: true,
    );
    if (isTextLarge(context)) {
      return Padding(
        padding: EdgeInsets.fromLTRB(look.margin, 24, look.margin, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [words, const Spacer(), const SizedBox(height: 16), pot],
        ),
      );
    }
    return SizedBox(
      height: width * 1.1,
      child: Stack(
        children: [
          Positioned(left: look.margin, top: 28, child: words),
          Positioned(right: look.margin, bottom: 0, child: pot),
        ],
      ),
    );
  }
}
