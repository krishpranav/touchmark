import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../look/parts.dart' show headlineScaler;
import '../look/look.dart';
import '../styles/atmospheric/atmospheric.dart';
import 'fill_or_scroll.dart';
import 'night.dart';
import 'stage_chart.dart';
import 'words.dart';

/// What you see when you wake: how long you slept, then how.
class MorningScreen extends StatefulWidget {
  MorningScreen({
    super.key,
    required this.nights,
    required this.usual,
    required this.onSetAlarm,
  }) : assert(nights.isNotEmpty, 'A morning needs a night before it.');

  /// Oldest first.
  final List<Night> nights;
  final Duration usual;
  final VoidCallback onSetAlarm;

  @override
  State<MorningScreen> createState() => _MorningScreenState();
}

class _MorningScreenState extends State<MorningScreen> {
  /// Keeps the horizon at the same height on every phone.
  static const _horizon = FractionalOffset(.5, .42);

  late int _index = widget.nights.length - 1;
  Phase? _selected;

  bool get _isLatest => _index == widget.nights.length - 1;

  void _show(int index) => setState(() {
    _index = index;
    _selected = null;
  });

  void _select(Phase phase) {
    if (identical(phase, _selected)) return;
    HapticFeedback.selectionClick();
    setState(() => _selected = phase);
  }

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final night = widget.nights[_index];
    final selected = _selected;
    return AnnotatedRegion(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              'assets/sleep/dawn.jpg',
              fit: BoxFit.cover,
              alignment: _horizon,
              excludeFromSemantics: true,
            ),
            FillOrScroll(
              child: SafeArea(
                minimum: const EdgeInsets.only(bottom: 16),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: look.margin),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _NightPicker(
                        title: nightTitle(night, isLatest: _isLatest),
                        onEarlier: _index == 0 ? null : () => _show(_index - 1),
                        onLater: _isLatest ? null : () => _show(_index + 1),
                      ),
                      const SizedBox(height: 26),
                      TimeAsleep(asleep: night.asleep),
                      const SizedBox(height: 14),
                      Text(
                        comparedWithUsual(night.asleep, widget.usual),
                        style: look.body,
                      ),
                      const SizedBox(height: 36),
                      const Spacer(),
                      StageChart(
                        night: night,
                        selected: selected,
                        onSelect: _select,
                      ),
                      const SizedBox(height: 22),
                      Text(
                        selected == null
                            ? wakingsOf(night)
                            : describePhase(selected),
                        style: look.body,
                      ),
                      const SizedBox(height: 26),
                      FilledButton(
                        onPressed: widget.onSetAlarm,
                        child: const Text("Set tonight's alarm"),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NightPicker extends StatelessWidget {
  const _NightPicker({
    required this.title,
    required this.onEarlier,
    required this.onLater,
  });

  final String title;
  final VoidCallback? onEarlier;
  final VoidCallback? onLater;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: look.title,
            textScaler: headlineScaler(context),
          ),
        ),
        IconButton(
          tooltip: 'Night before',
          onPressed: onEarlier,
          icon: const Icon(Icons.chevron_left_rounded, size: 30),
        ),
        // Sets the chevron itself on the margin, not its touch area.
        Transform.translate(
          offset: const Offset(10, 0),
          child: IconButton(
            tooltip: 'Night after',
            onPressed: onLater,
            icon: const Icon(Icons.chevron_right_rounded, size: 30),
          ),
        ),
      ],
    );
  }
}

/// "7 h 20 min" across the sky: tall numerals, small units.
class TimeAsleep extends StatelessWidget {
  const TimeAsleep({super.key, required this.asleep});

  static const _numeral = 152.0;
  static const _unit = 34.0;

  final Duration asleep;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return Semantics(
      label: '${length(asleep)} asleep',
      excludeSemantics: true,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Text.rich(
          TextSpan(
            children: [
              _part('${asleep.inHours}', _numeral, look),
              _part(' h  ', _unit, look),
              _part('${asleep.inMinutes % 60}', _numeral, look),
              _part(' min', _unit, look),
            ],
          ),
          maxLines: 1,
          softWrap: false,
          textScaler: TextScaler.noScaling,
          strutStyle: const StrutStyle(
            fontSize: _numeral,
            height: .8,
            forceStrutHeight: true,
          ),
        ),
      ),
    );
  }

  static TextSpan _part(String text, double size, Look look) => TextSpan(
    text: text,
    style: size == _numeral
        ? Atmospheric.figure(size)
        : look.title.sized(size).copyWith(fontWeight: FontWeight.w500),
  );
}
