import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../look/look.dart';
import '../../look/parts.dart';
import 'tariff.dart';

/// Forty-eight bars, one for each half hour of the day, against a scale in
/// pence. Slide a finger along it to read any of them.
class PriceChart extends StatelessWidget {
  const PriceChart({
    required this.tariff,
    required this.now,
    required this.read,
    required this.cheap,
    required this.cheapLength,
    required this.onRead,
    super.key,
  });

  final Tariff tariff;

  /// The slot we are in, the one being read, and where the cheap hours begin.
  final int now;
  final int read;
  final int cheap;
  final int cheapLength;
  final ValueChanged<int> onRead;

  /// Of the screen, within reason.
  static const _share = .42;

  void _onTouch(double x, double width) {
    final slot = (x / width * tariff.prices.length).floor();
    onRead(slot.clamp(0, tariff.prices.length - 1));
  }

  String _spoken(int slot) =>
      '${tariff.prices[slot]} pence at ${Tariff.timeOf(slot)}';

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final last = tariff.prices.length - 1;
    final height = (MediaQuery.sizeOf(context).height * _share).clamp(
      240.0,
      380.0,
    );
    return Semantics(
      container: true,
      slider: true,
      label: 'Prices today',
      value: _spoken(read),
      increasedValue: _spoken(math.min(read + 1, last)),
      decreasedValue: _spoken(math.max(read - 1, 0)),
      onIncrease: () => onRead(math.min(read + 1, last)),
      onDecrease: () => onRead(math.max(read - 1, 0)),
      child: LayoutBuilder(
        builder: (context, box) => GestureDetector(
          onTapDown: (touch) => _onTouch(touch.localPosition.dx, box.maxWidth),
          onHorizontalDragUpdate: (touch) =>
              _onTouch(touch.localPosition.dx, box.maxWidth),
          child: CustomPaint(
            size: Size(box.maxWidth, height),
            painter: _Bars(
              chart: this,
              look: look,
              label: look.label.copyWith(
                fontSize: headlineScaler(context).scale(look.label.fontSize!),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Bars extends CustomPainter {
  const _Bars({required this.chart, required this.look, required this.label});

  final PriceChart chart;
  final Look look;
  final TextStyle label;

  static const _step = 10; // Pence between two lines.
  static const _hours = 6;
  static const _gap = 2.0;

  @override
  void paint(Canvas canvas, Size size) {
    final foot = size.height - label.fontSize! * 1.35 - 10;
    final top = (chart.tariff.dearest / _step).ceil() * _step;
    final head = label.fontSize! + 8;
    double heightOf(num pence) => foot - (foot - head) * pence / top;
    _paintScale(canvas, size, top, heightOf);
    _paintBars(canvas, size, foot, heightOf);
    _paintHours(canvas, size, foot);
    _paintCheap(canvas, size, heightOf);
  }

  void _paintScale(
    Canvas canvas,
    Size size,
    int top,
    double Function(num) heightOf,
  ) {
    final line = Paint()
      ..color = look.line
      ..strokeWidth = 1;
    for (var pence = _step; pence <= top; pence += _step) {
      final y = heightOf(pence).roundToDouble() + .5;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), line);
      if (heightOf(chart.tariff.prices.first) < y + label.fontSize! * 1.5) {
        continue; // The first bars stand where its name would.
      }
      _write(canvas, '${pence}p', Offset(0, y - label.fontSize! * 1.35 - 1));
    }
  }

  void _paintBars(
    Canvas canvas,
    Size size,
    double foot,
    double Function(num) heightOf,
  ) {
    final prices = chart.tariff.prices;
    final step = size.width / prices.length;
    final past = Color.lerp(look.field, look.ink, .34)!;
    for (final (slot, price) in prices.indexed) {
      final color = switch (slot) {
        _ when slot == chart.read => look.signal,
        _ when slot < chart.now => past,
        _ => look.ink,
      };
      canvas.drawRect(
        Rect.fromLTRB(
          slot * step + _gap / 2,
          heightOf(price),
          (slot + 1) * step - _gap / 2,
          foot,
        ),
        Paint()..color = color,
      );
    }
  }

  void _paintHours(Canvas canvas, Size size, double foot) {
    for (var hour = 0; hour < 24; hour += _hours) {
      final x = size.width * hour / 24;
      _write(
        canvas,
        '${hour.toString().padLeft(2, '0')}:00',
        Offset(x + 1, foot + 8),
      );
    }
  }

  /// A bracket over the cheap hours, with what they cost.
  void _paintCheap(Canvas canvas, Size size, double Function(num) heightOf) {
    final step = size.width / chart.tariff.prices.length;
    final from = chart.cheap * step + _gap / 2;
    final to = (chart.cheap + chart.cheapLength) * step - _gap / 2;
    final y = heightOf(10.6).roundToDouble();
    final pen = Paint()
      ..color = look.ink
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    canvas.drawPath(
      Path()
        ..moveTo(from + 1, y + 8)
        ..lineTo(from + 1, y)
        ..lineTo(to - 1, y)
        ..lineTo(to - 1, y + 8),
      pen,
    );
    final pence = chart.tariff.average(chart.cheap, chart.cheapLength);
    _write(
      canvas,
      '${pence.toStringAsFixed(1)}p',
      Offset((from + to) / 2, y - label.fontSize! * 1.35 - 4),
      style: label.copyWith(color: look.ink, fontWeight: FontWeight.w700),
      isCentered: true,
    );
  }

  void _write(
    Canvas canvas,
    String text,
    Offset at, {
    TextStyle? style,
    bool isCentered = false,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: style ?? label.copyWith(color: look.soft),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(
      canvas,
      isCentered ? at.translate(-painter.width / 2, 0) : at,
    );
    painter.dispose();
  }

  @override
  bool shouldRepaint(_Bars old) =>
      old.chart.tariff != chart.tariff ||
      old.chart.read != chart.read ||
      old.chart.now != chart.now ||
      old.look != look ||
      old.label != label;
}
