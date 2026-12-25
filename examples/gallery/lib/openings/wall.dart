import 'package:material_ui/material_ui.dart';

import '../look/look.dart';
import '../look/parts.dart';

/// Wall: three or four facts, each set as wide as the screen.
///
/// Good when there is nothing to photograph and the facts are what people came
/// for, to be read while walking.
class Wall extends StatelessWidget {
  const Wall({required this.onShow, super.key});

  final VoidCallback onShow;

  static const _facts = ['The Third Man', '20:45', 'Screen 3', 'Row F, 12'];
  static const _now = 1; // The fact that matters first.

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return Field(
      action: PinnedAction('Show the code at the door', onPressed: onShow),
      // The facts share what height there is, whatever the typeface leaves.
      rest: Padding(
        padding: EdgeInsets.fromLTRB(look.margin, 10, look.margin, 12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (index, fact) in _facts.indexed)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Poster(
                  fact,
                  style: look.figure.copyWith(
                    color: index == _now ? look.signal : look.ink,
                  ),
                ),
              ),
            Balanced(
              'Doors open at 20:30. You are 11 minutes away on foot.',
              style: look.body.copyWith(color: look.ink),
            ),
          ],
        ),
      ),
      children: const [],
    );
  }
}
