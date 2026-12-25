import 'package:material_ui/material_ui.dart';

/// A paragraph whose first letter is as tall as [rows] rows of its text.
///
/// The words beside the letter are measured, so the text goes on without a gap
/// on every phone and at every text size.
class DropCap extends StatelessWidget {
  const DropCap(
    this.text, {
    required this.style,
    required this.capStyle,
    this.rows = 3,
    this.capHeight = .7,
    this.textCapHeight = .7,
    super.key,
  });

  final String text;
  final TextStyle style;

  /// Its size is worked out here.
  final TextStyle capStyle;
  final int rows;

  /// How tall a capital is for a size of 1, in each of the two typefaces.
  final double capHeight;
  final double textCapHeight;

  static const _gap = 8.0;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final scaler = MediaQuery.textScalerOf(context);
      final inherited = DefaultTextStyle.of(context).style;
      final style = inherited.merge(this.style);
      final row = scaler.scale(style.fontSize!) * style.height!;
      final rise = row * (rows - 1); // From the first baseline to the last.
      final size =
          (rise + scaler.scale(style.fontSize!) * textCapHeight) / capHeight;
      final capText = TextSpan(
        text: text.characters.first,
        style: inherited.merge(capStyle).copyWith(fontSize: size, height: 1),
      );
      final (capWidth, capBaseline) = _measure(capText, TextScaler.noScaling);
      final (_, firstBaseline) = _measure(
        TextSpan(text: 'x', style: style),
        scaler,
      );
      final indent = capWidth + _gap;
      final words = text.characters.skip(1).toString();
      final split = _split(words, style, box.maxWidth - indent, scaler);
      return Semantics(
        label: text,
        excludeSemantics: true,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: 0,
              top: firstBaseline + rise - capBaseline,
              child: Text.rich(capText, textScaler: TextScaler.noScaling),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.only(left: indent),
                  child: Text(words.substring(0, split), style: style),
                ),
                if (split < words.length)
                  Text(words.substring(split).trimLeft(), style: style),
              ],
            ),
          ],
        ),
      );
    },
  );

  /// The width of [text], and where its first baseline is.
  static (double, double) _measure(TextSpan text, TextScaler scaler) {
    final painter = TextPainter(
      text: text,
      textDirection: TextDirection.ltr,
      textScaler: scaler,
    )..layout();
    final measured = (
      painter.width,
      painter.computeDistanceToActualBaseline(TextBaseline.alphabetic),
    );
    painter.dispose();
    return measured;
  }

  /// How many letters fit beside the cap.
  int _split(String words, TextStyle style, double width, TextScaler scaler) {
    final painter = TextPainter(
      text: TextSpan(text: words, style: style),
      textDirection: TextDirection.ltr,
      textScaler: scaler,
      maxLines: rows,
    )..layout(maxWidth: width);
    final end = painter.didExceedMaxLines
        ? painter.getPositionForOffset(Offset(width, painter.height - 1)).offset
        : words.length;
    painter.dispose();
    if (end >= words.length) return words.length;
    final space = words.lastIndexOf(' ', end);
    return space < 0 ? end : space;
  }
}
