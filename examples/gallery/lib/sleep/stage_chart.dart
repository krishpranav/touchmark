import 'package:material_ui/material_ui.dart';

import '../look/look.dart';
import '../look/parts.dart' show isTextLarge;
import 'night.dart';
import 'words.dart';

/// The night from left to right, one row per stage. Touch it to read a phase.
class StageChart extends StatelessWidget {
  const StageChart({
    super.key,
    required this.night,
    required this.selected,
    required this.onSelect,
  });

  static const _rowHeight = 46.0;
  static const _labelWidth = 86.0;

  final Night night;
  final Phase? selected;
  final ValueChanged<Phase> onSelect;

  @override
  Widget build(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.6);
    final rowHeight = _rowHeight * scale;
    return Column(
      children: [
        SizedBox(
          height: rowHeight * Stage.values.length,
          child: Row(
            children: [
              SizedBox(
                width: _labelWidth * scale,
                child: Column(
                  children: [
                    for (final stage in Stage.values)
                      SizedBox(
                        height: rowHeight,
                        child: _StageLabel(
                          stage: stage,
                          spent: night.spent(stage),
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: _Plot(
                  night: night,
                  selected: selected,
                  onSelect: onSelect,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: EdgeInsets.only(left: _labelWidth * scale),
          child: _TimeAxis(night: night),
        ),
      ],
    );
  }
}

class _StageLabel extends StatelessWidget {
  const _StageLabel({required this.stage, required this.spent});

  final Stage stage;
  final Duration spent;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return MergeSemantics(
      child: Align(
        alignment: Alignment.centerLeft,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                stage.label,
                style: look.label.copyWith(
                  color: look.ink,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(length(spent), style: look.label.copyWith(color: look.soft)),
            ],
          ),
        ),
      ),
    );
  }
}

class _Plot extends StatelessWidget {
  const _Plot({
    required this.night,
    required this.selected,
    required this.onSelect,
  });

  final Night night;
  final Phase? selected;
  final ValueChanged<Phase> onSelect;

  void _read(BuildContext context, Offset at) =>
      onSelect(night.phaseAt(at.dx / context.size!.width));

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Sleep stages from ${clock(night.start)} to ${clock(night.end)}',
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (details) => _read(context, details.localPosition),
      onHorizontalDragUpdate: (details) =>
          _read(context, details.localPosition),
      child: CustomPaint(
        size: Size.infinite,
        painter: StagePainter(
          night: night,
          selected: selected,
          look: Look.of(context),
        ),
      ),
    ),
  );
}

/// Where each phase of [night] sits on a plot of [size].
List<(Phase, Rect)> layOutPhases(Night night, Size size, double thickness) {
  final rowHeight = size.height / Stage.values.length;
  return [
    for (final phase in night.phases)
      (
        phase,
        Rect.fromLTRB(
          night.shareOf(phase.start) * size.width,
          (phase.stage.index + .5) * rowHeight - thickness / 2,
          night.shareOf(phase.end) * size.width,
          (phase.stage.index + .5) * rowHeight + thickness / 2,
        ),
      ),
  ];
}

/// Warm when awake, darker the deeper the sleep.
Color colorOf(Stage stage) => switch (stage) {
  Stage.awake => const Color(0xFFDD5529),
  Stage.rem => const Color(0xFF4C8AD6),
  Stage.light => const Color(0xFF2E61A8),
  Stage.deep => const Color(0xFF11294F),
};

class StagePainter extends CustomPainter {
  const StagePainter({
    required this.night,
    required this.selected,
    required this.look,
  });

  static const _thickness = 24.0;
  static const _corner = Radius.circular(4);
  static const _connector = 1.5;
  static const _unselected = .3;

  final Night night;
  final Phase? selected;
  final Look look;

  @override
  void paint(Canvas canvas, Size size) {
    final rowHeight = size.height / Stage.values.length;
    final hairline = Paint()..color = look.line;
    for (var row = 0; row <= Stage.values.length; row++) {
      canvas.drawRect(
        Rect.fromLTWH(0, row * rowHeight - .5, size.width, 1),
        hairline,
      );
    }
    final bars = layOutPhases(night, size, _thickness);
    final line = Paint()
      ..color = look.ink.withValues(alpha: selected == null ? .5 : .2)
      ..strokeWidth = _connector;
    for (var i = 1; i < bars.length; i++) {
      final from = bars[i - 1].$2;
      final to = bars[i].$2;
      canvas.drawLine(
        Offset(to.left, from.center.dy),
        Offset(to.left, to.center.dy),
        line,
      );
    }
    for (final (phase, bar) in bars) {
      final isQuiet = selected != null && !identical(phase, selected);
      canvas.drawRRect(
        RRect.fromRectAndRadius(bar.inflate(_connector / 2), _corner),
        Paint()
          ..color = colorOf(phase.stage)
              .withValues(alpha: isQuiet ? _unselected : 1),
      );
    }
  }

  @override
  bool shouldRepaint(StagePainter old) =>
      old.night != night || old.selected != selected || old.look != look;
}

/// Bedtime and getting up at the ends, and round hours where they fit.
class _TimeAxis extends StatelessWidget {
  const _TimeAxis({required this.night});

  static const _step = 2; // hours
  static const _clearance = .2; // of the width, to either end

  final Night night;

  List<DateTime> get _hours {
    final midnight = DateTime(night.end.year, night.end.month, night.end.day);
    return [
      for (var hour = 0; hour < Duration.hoursPerDay; hour += _step)
        midnight.add(Duration(hours: hour)),
    ].where((moment) {
      final share = night.shareOf(moment);
      return share > _clearance && share < 1 - _clearance;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return ExcludeSemantics(
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.2,
        child: SizedBox(
          height: 20,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              for (final moment in [
                night.start,
                if (!isTextLarge(context)) ..._hours,
                night.end,
              ])
                Align(
                  alignment: Alignment(night.shareOf(moment) * 2 - 1, 0),
                  child: Text(
                    clock(moment),
                    style: look.label.copyWith(color: look.soft),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
