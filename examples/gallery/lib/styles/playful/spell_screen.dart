import 'package:material_ui/material_ui.dart';

import '../../look/look.dart';
import '../../look/parts.dart';
import 'sticker.dart';
import 'words.dart';

/// One picture, one gap, three letters to choose from.
class SpellScreen extends StatefulWidget {
  const SpellScreen({
    required this.word,
    required this.onSay,
    required this.onSolved,
    super.key,
  });

  final Word word;

  /// Reads the word aloud.
  final VoidCallback onSay;
  final VoidCallback onSolved;

  @override
  State<SpellScreen> createState() => _SpellScreenState();
}

class _SpellScreenState extends State<SpellScreen> {
  String? _tried;

  bool get _isRight => _tried == widget.word.answer;

  void _try(String letter) {
    setState(() => _tried = letter);
    if (_isRight) widget.onSolved();
  }

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return Field(
      bar: _Bar(onSay: widget.onSay),
      rest: Column(
        children: [
          const Spacer(),
          _Slots(widget.word, tried: _tried),
          const Spacer(),
          _Letters(widget.word, tried: _tried, onTap: _try),
          SizedBox(height: 16 + MediaQuery.paddingOf(context).bottom),
        ],
      ),
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: look.margin - 6),
          child: Sticker(
            widget.word.picture,
            tilt: -5,
            edge: 8,
            label: 'A picture of the word',
          ),
        ),
      ],
    );
  }
}

/// Where something is missing, or was wrong: darker than the field.
Color _hole(Look look) =>
    Color.lerp(look.field, shadeOf(look.field), look.isDark ? .7 : .32)!;

class _Bar extends StatelessWidget {
  const _Bar({required this.onSay});

  final VoidCallback onSay;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final button = IconButton.styleFrom(
      backgroundColor: look.raised,
      foregroundColor: look.ink,
      minimumSize: const Size.square(60),
      iconSize: 30,
    );
    return Padding(
      padding: EdgeInsets.fromLTRB(look.margin, 6, look.margin, 14),
      child: Row(
        children: [
          IconButton(
            style: button,
            tooltip: 'Back to my stickers',
            onPressed: () => Navigator.maybePop(context),
            icon: const Icon(Icons.arrow_back_rounded),
          ),
          const Spacer(),
          IconButton(
            style: button,
            tooltip: 'Say the word',
            onPressed: onSay,
            icon: const Icon(Icons.volume_up_rounded),
          ),
        ],
      ),
    );
  }
}

/// The word, one white tile to a letter, and a hole where one is missing.
class _Slots extends StatelessWidget {
  const _Slots(this.word, {required this.tried});

  final Word word;
  final String? tried;

  static const _gap = 8.0;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final letters = word.text.split('');
    final isRight = tried == word.answer;
    final width =
        (MediaQuery.sizeOf(context).width -
            look.margin * 2 -
            _gap * (letters.length - 1)) /
        letters.length;
    return Semantics(
      label: isRight
          ? word.text
          : [
              for (final (i, letter) in letters.indexed)
                i == word.missing ? 'a gap' : letter,
            ].join(', '),
      excludeSemantics: true,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (final (i, letter) in letters.indexed) ...[
            if (i > 0) const SizedBox(width: _gap),
            _Tile(
              i == word.missing && !isRight ? '' : letter,
              width: width,
              color: i == word.missing && !isRight ? _hole(look) : look.raised,
            ),
          ],
        ],
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile(this.letter, {required this.width, required this.color});

  final String letter;
  final double width;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return AnimatedContainer(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 220),
      width: width,
      height: width * 1.12,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Transform.translate(
        offset: Offset(0, -width * .07), // Most letters are short: lift them.
        child: Text(
          letter,
          textScaler: TextScaler.noScaling,
          style: look.figure.copyWith(fontSize: width * .92, color: look.ink),
        ),
      ),
    );
  }
}

class _Letters extends StatelessWidget {
  const _Letters(this.word, {required this.tried, required this.onTap});

  final Word word;
  final String? tried;
  final ValueChanged<String> onTap;

  static const _size = 108.0;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final colors = look.pairs;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (final (i, letter) in word.choices.indexed) ...[
          if (i > 0) const SizedBox(width: 14),
          _Letter(
            letter,
            pair: colors[i],
            isWrong: tried == letter && letter != word.answer,
            onTap: () => onTap(letter),
          ),
        ],
      ],
    );
  }
}

class _Letter extends StatelessWidget {
  const _Letter(
    this.letter, {
    required this.pair,
    required this.isWrong,
    required this.onTap,
  });

  final String letter;
  final Pair pair;
  final bool isWrong;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return Semantics(
      container: true,
      button: true,
      label: isWrong ? '$letter, not this one' : letter,
      excludeSemantics: true,
      onTap: isWrong ? null : onTap,
      child: Material(
        color: isWrong ? _hole(look) : pair.field,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: isWrong ? null : onTap,
          child: SizedBox.square(
            dimension: _Letters._size,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Text(
                  letter,
                  textScaler: TextScaler.noScaling,
                  style: look.figure.copyWith(
                    color: isWrong ? look.ink.withValues(alpha: .35) : pair.ink,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
