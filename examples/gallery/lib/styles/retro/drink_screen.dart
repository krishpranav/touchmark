import 'package:material_ui/material_ui.dart';

import '../../look/look.dart';
import '../../look/parts.dart';
import 'diner.dart';

/// One glass, seen from above, and three sizes.
class DrinkScreen extends StatefulWidget {
  const DrinkScreen({required this.onAdd, super.key});

  /// Gets the price in cents.
  final ValueChanged<int> onAdd;

  @override
  State<DrinkScreen> createState() => _DrinkScreenState();
}

class _DrinkScreenState extends State<DrinkScreen> {
  static const _sizes = [('Small', 300), ('Large', 425), ('Jug', 890)];
  static const _glass = 1.2; // Of the screen's width: it runs off the right.
  static const _share = .5; // Of the screen's height, at most.

  int _size = 1;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final screen = MediaQuery.sizeOf(context);
    final width = (screen.width * _glass).clamp(0, screen.height * _share);
    return Field(
      action: PinnedAction(
        'Add for ${dollars(_sizes[_size].$2)}',
        onPressed: () => widget.onAdd(_sizes[_size].$2),
      ),
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(look.margin, 4, look.margin, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Poster('Iced tea', style: look.figure.copyWith(color: look.ink)),
              Text(
                'Black tea, orange, two cubes of ice.\n'
                'We refill it until ten.',
                style: look.body.copyWith(color: look.ink),
              ),
            ],
          ),
        ),
        const SizedBox(height: 26),
        SizedBox(
          height: width.toDouble(),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: screen.width * .16,
                height: width.toDouble(),
                child: const Cutout(
                  AssetImage('assets/objects/iced_tea.webp'),
                  label: 'A glass of iced tea with a slice of orange',
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 26),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: look.margin),
          child: SegmentedButton<int>(
            showSelectedIcon: false,
            segments: [
              for (final (index, (name, _)) in _sizes.indexed)
                ButtonSegment(value: index, label: Text(name)),
            ],
            selected: {_size},
            onSelectionChanged: (chosen) =>
                setState(() => _size = chosen.single),
          ),
        ),
      ],
    );
  }
}
