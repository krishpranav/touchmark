import 'package:material_ui/material_ui.dart';

import '../../look/look.dart';
import '../../look/parts.dart';
import 'sticker.dart';
import 'words.dart';

/// Every word spelled so far, as a sticker. The next one shows only its shape.
class BookScreen extends StatelessWidget {
  const BookScreen({required this.onNext, super.key});

  final VoidCallback onNext;

  /// Fewer to a row as the text grows, so no word breaks.
  static int _perRow(BuildContext context) =>
      switch (MediaQuery.textScalerOf(context).scale(1)) {
        > 2.5 => 1,
        > 1.5 => 2,
        _ => 3,
      };

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final columns = _perRow(context);
    return Field(
      action: PinnedAction('Spell the next one', onPressed: onNext),
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(look.margin, 8, look.margin, 20),
          child: Text(
            'I can spell',
            textScaler: headlineScaler(context),
            style: look.headline.copyWith(fontSize: 56, color: look.ink),
          ),
        ),
        for (var row = 0; row < Prize.book.length; row += columns)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = row; i < row + columns; i++)
                  Expanded(
                    child: i < Prize.book.length
                        ? _Place(Prize.book[i])
                        : const SizedBox.shrink(),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Place extends StatelessWidget {
  const _Place(this.prize);

  final Prize prize;

  static const _height = 126.0;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return Semantics(
      container: true,
      label: prize.isEarned ? prize.word : 'The next sticker',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 20),
        child: Column(
          children: [
            SizedBox(
              height: _height,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 7),
                child: Center(
                  child: Sticker(
                    prize.picture,
                    tilt: prize.tilt,
                    edge: 4,
                    isMissing: !prize.isEarned,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              prize.isEarned ? prize.word : '?',
              style: look.title.copyWith(color: look.ink),
            ),
          ],
        ),
      ),
    );
  }
}
