import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../look/look.dart';
import '../../look/parts.dart';
import 'shelf_screen.dart';
import 'tea.dart';

/// The tea is steeping: what is left, as large as the phone allows.
class TimerScreen extends StatefulWidget {
  const TimerScreen({
    required this.tea,
    required this.onStop,
    this.elapsed = Duration.zero,
    super.key,
  });

  final Tea tea;

  /// How long it has been steeping already.
  final Duration elapsed;
  final VoidCallback onStop;

  @override
  State<TimerScreen> createState() => _TimerScreenState();
}

class _TimerScreenState extends State<TimerScreen> {
  static const _tick = Duration(seconds: 1);

  late var _left = widget.tea.steep - widget.elapsed;
  late final Timer _timer = Timer.periodic(_tick, _onTick);

  @override
  void initState() {
    super.initState();
    _timer; // Starts it.
  }

  void _onTick(Timer timer) {
    setState(() => _left -= _tick);
    if (_left <= Duration.zero) timer.cancel();
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  bool get _isReady => _left <= Duration.zero;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return Field(
      action: PinnedAction(
        _isReady ? 'Done' : 'Stop',
        gap: 0,
        onPressed: widget.onStop,
      ),
      rest: const Teapot(),
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: look.margin),
          child: Transform.translate(
            offset: const Offset(-8, 0), // Its first digit carries air.
            child: _Figure(_left, isReady: _isReady),
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: look.margin),
          child: Text(
            _isReady ? 'Pour it now' : widget.tea.name,
            textScaler: headlineScaler(context),
            style: look.headline.copyWith(color: look.ink),
          ),
        ),
      ],
    );
  }
}

/// As wide as the screen, whatever the digits.
class _Figure extends StatelessWidget {
  const _Figure(this.left, {required this.isReady});

  final Duration left;
  final bool isReady;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.displayLarge!;
    return FittedBox(
      child: Text(
        clockOf(left),
        semanticsLabel: isReady ? 'Ready' : '${spokenTime(left)} left',
        softWrap: false,
        textScaler: TextScaler.noScaling,
        style: style.copyWith(
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}
