import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

/// Text whose rows are about equally long, so no word stands alone on the last
/// one. For headlines and short paragraphs.
class Balanced extends StatelessWidget {
  const Balanced(this.text, {required this.style, this.scaler, super.key});

  final String text;
  final TextStyle style;
  final TextScaler? scaler;

  @override
  Widget build(BuildContext context) => _Narrow(
    direction: Directionality.of(context),
    child: Text(text, style: style, textScaler: scaler),
  );
}

/// Gives its child the least width that makes it no taller.
class _Narrow extends SingleChildRenderObjectWidget {
  const _Narrow({required this.direction, required super.child});

  final TextDirection direction;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderNarrow(direction);

  @override
  void updateRenderObject(BuildContext context, _RenderNarrow box) =>
      box.textDirection = direction;
}

class _RenderNarrow extends RenderAligningShiftedBox {
  _RenderNarrow(TextDirection direction)
    : super(
        alignment: AlignmentDirectional.centerStart,
        textDirection: direction,
      );

  static const _close = 2.0; // Points: near enough to stop looking.

  /// What the child gets of [constraints].
  BoxConstraints _narrowed(BoxConstraints constraints) {
    final loose = constraints.loosen();
    final most = constraints.maxWidth;
    if (!most.isFinite) return loose;
    double heightAt(double width) =>
        child!.getDryLayout(loose.copyWith(maxWidth: width)).height;
    final least = heightAt(most);
    final longestWord = child!.getMinIntrinsicWidth(double.infinity);
    var (low, high) = (longestWord.clamp(most / 2, most), most);
    if (heightAt(low) <= least) return loose; // One row, or short ones.
    while (high - low > _close) {
      final middle = (low + high) / 2;
      heightAt(middle) > least ? low = middle : high = middle;
    }
    return loose.copyWith(maxWidth: high);
  }

  @override
  void performLayout() {
    child!.layout(_narrowed(constraints), parentUsesSize: true);
    size = constraints.constrain(child!.size);
    alignChild();
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      constraints.constrain(child!.getDryLayout(_narrowed(constraints)));

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) => child!.getDryBaseline(_narrowed(constraints), baseline);
}
