import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'alarm.dart';
import 'daybreak.dart';

/// Hours and minutes to spin, the chosen time in the middle.
class TimeWheels extends StatelessWidget {
  const TimeWheels({
    super.key,
    required this.time,
    required this.height,
    required this.onChanged,
  });

  static const _minuteStep = 5;
  static const _digitSize = 1.22; // of a row's height

  final ClockTime time;
  final double height;
  final ValueChanged<ClockTime> onChanged;

  @override
  Widget build(BuildContext context) {
    final row = height / 2.35;
    // The wheel clips each row, so a line is exactly one row tall.
    final digits = Daybreak.figure(row * _digitSize, color: Daybreak.white)
        .copyWith(
          height: 1 / _digitSize,
          leadingDistribution: TextLeadingDistribution.even,
          fontFeatures: const [FontFeature.tabularFigures()],
        );
    return SizedBox(
      height: height,
      child: _FadedEnds(
        child: Row(
          children: [
            Expanded(
              child: _Wheel(
                label: 'Hour',
                alignment: Alignment.centerRight,
                count: Duration.hoursPerDay,
                value: time.hour,
                rowHeight: row,
                style: digits,
                onChanged: (hour) => onChanged(ClockTime(hour, time.minute)),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(row * .04, 0, row * .04, row * .14),
              child: Text(
                ':',
                style: digits,
                textScaler: TextScaler.noScaling,
                semanticsLabel: '',
              ),
            ),
            Expanded(
              child: _Wheel(
                label: 'Minute',
                alignment: Alignment.centerLeft,
                count: Duration.minutesPerHour ~/ _minuteStep,
                step: _minuteStep,
                value: time.minute ~/ _minuteStep,
                rowHeight: row,
                style: digits,
                onChanged: (index) =>
                    onChanged(ClockTime(time.hour, index * _minuteStep)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The times above and below roll out of sight instead of being cut.
class _FadedEnds extends StatelessWidget {
  const _FadedEnds({required this.child});

  static const _solid = Color(0xFFFFFFFF);
  static const _clear = Color(0x00FFFFFF);

  final Widget child;

  @override
  Widget build(BuildContext context) => ShaderMask(
    blendMode: BlendMode.dstIn,
    shaderCallback: (bounds) => const LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [_clear, _solid, _solid, _clear],
      stops: [.04, .3, .7, .96],
    ).createShader(bounds),
    child: child,
  );
}

class _Wheel extends StatefulWidget {
  const _Wheel({
    required this.label,
    required this.alignment,
    required this.count,
    required this.value,
    required this.rowHeight,
    required this.style,
    required this.onChanged,
    this.step = 1,
  });

  final String label;
  final Alignment alignment;
  final int count;
  final int step;
  final int value;
  final double rowHeight;
  final TextStyle style;
  final ValueChanged<int> onChanged;

  @override
  State<_Wheel> createState() => _WheelState();
}

class _WheelState extends State<_Wheel> {
  late final _controller = FixedExtentScrollController(
    initialItem: widget.value,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _turn(int by) => _controller.animateToItem(
    _controller.selectedItem + by,
    duration: const Duration(milliseconds: 200),
    curve: Curves.easeOut,
  );

  @override
  Widget build(BuildContext context) => Semantics(
    label: widget.label,
    value: _digits(widget.value),
    increasedValue: _digits((widget.value + 1) % widget.count),
    decreasedValue: _digits((widget.value - 1) % widget.count),
    onIncrease: () => _turn(1),
    onDecrease: () => _turn(-1),
    child: ExcludeSemantics(
      child: ListWheelScrollView.useDelegate(
        controller: _controller,
        itemExtent: widget.rowHeight,
        physics: const FixedExtentScrollPhysics(),
        diameterRatio: 2.2,
        perspective: .0012,
        overAndUnderCenterOpacity: .36,
        onSelectedItemChanged: (index) {
          HapticFeedback.selectionClick();
          widget.onChanged(index % widget.count);
        },
        childDelegate: ListWheelChildLoopingListDelegate(
          children: [
            for (var index = 0; index < widget.count; index++)
              Align(
                alignment: widget.alignment,
                child: Text(
                  _digits(index),
                  style: widget.style,
                  textScaler: TextScaler.noScaling,
                ),
              ),
          ],
        ),
      ),
    ),
  );

  String _digits(int index) => (index * widget.step).toString().padLeft(2, '0');
}
