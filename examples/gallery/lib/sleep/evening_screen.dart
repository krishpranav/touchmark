import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../look/parts.dart' show headlineScaler;
import '../look/look.dart';
import 'alarm.dart';
import 'fill_or_scroll.dart';
import 'time_wheels.dart';
import 'words.dart';

/// The last thing you touch at night: when to wake, and the sleep that leaves.
class EveningScreen extends StatefulWidget {
  const EveningScreen({
    super.key,
    this.alarm = sampleAlarm,
    this.asleepBy = sampleAsleepBy,
  });

  final Alarm alarm;
  final ClockTime asleepBy;

  @override
  State<EveningScreen> createState() => _EveningScreenState();
}

class _EveningScreenState extends State<EveningScreen> {
  static const _wheelShare = .29; // of the screen's height

  late Alarm _alarm = widget.alarm;

  void _change(Alarm alarm) => setState(() => _alarm = alarm);

  void _toggle() {
    HapticFeedback.mediumImpact();
    _change(_alarm.copyWith(isOn: !_alarm.isOn));
  }

  @override
  Widget build(BuildContext context) => AnnotatedRegion(
    value: SystemUiOverlayStyle.light,
    child: Scaffold(
      body: FillOrScroll(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: _DuskSky(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const _Header(),
                    TimeWheels(
                      time: _alarm.time,
                      height: MediaQuery.sizeOf(context).height * _wheelShare,
                      onChanged: (time) => _change(_alarm.copyWith(time: time)),
                    ),
                    const SizedBox(height: 10),
                    // Keeps the words in the glow, right above the city.
                    const Spacer(),
                    // More than this would push it down into the city.
                    MediaQuery.withClampedTextScaling(
                      maxScaleFactor: 1.5,
                      child: _SleepLeft(
                        alarm: _alarm,
                        asleepBy: widget.asleepBy,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            _Controls(alarm: _alarm, onChanged: _change, onToggle: _toggle),
          ],
        ),
      ),
    ),
  );
}

/// What is on but not to be pressed: the lamp, turned down.
Color _dim(Look look) => Color.lerp(look.field, look.signal, .22)!;

/// The sky grows with what stands in it, and the city stays below that.
class _DuskSky extends StatelessWidget {
  const _DuskSky({required this.child});

  static const _cityHeight = .35; // of the width, like the picture's

  /// Reads on the last light, right above the city.
  static const ink = Color(0xFF2B1216);

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return Stack(
      fit: StackFit.passthrough,
      children: [
        Positioned.fill(
          child: Image.asset(
            'assets/sleep/dusk.jpg',
            fit: BoxFit.cover,
            alignment: Alignment.bottomCenter,
            excludeFromSemantics: true,
          ),
        ),
        SafeArea(
          bottom: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              look.margin,
              0,
              look.margin,
              MediaQuery.sizeOf(context).width * _cityHeight,
            ),
            child: child,
          ),
        ),
      ],
    );
  }
}

class _Controls extends StatelessWidget {
  const _Controls({
    required this.alarm,
    required this.onChanged,
    required this.onToggle,
  });

  final Alarm alarm;
  final ValueChanged<Alarm> onChanged;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: look.margin),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Days(
              selected: alarm.days,
              onToggle: (day) => onChanged(alarm.toggleDay(day)),
            ),
            const SizedBox(height: 10),
            _GentleSwitch(
              isOn: alarm.isGentle,
              onChanged: (isGentle) =>
                  onChanged(alarm.copyWith(isGentle: isGentle)),
            ),
            const SizedBox(height: 12),
            _SetButton(alarm: alarm, onPressed: onToggle),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return Row(
      children: [
        Transform.translate(
          offset: const Offset(-12, 0),
          child: IconButton(
            tooltip: 'Back',
            onPressed: () => Navigator.of(context).maybePop(),
            icon: const Icon(Icons.arrow_back_rounded, size: 26),
          ),
        ),
        Expanded(
          child: Transform.translate(
            offset: const Offset(-8, 0),
            child: Text(
              'Tomorrow morning',
              textScaler: headlineScaler(context),
              style: look.title,
            ),
          ),
        ),
      ],
    );
  }
}

class _SleepLeft extends StatelessWidget {
  const _SleepLeft({required this.alarm, required this.asleepBy});

  final Alarm alarm;
  final ClockTime asleepBy;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return MergeSemantics(
      child: Column(
        children: [
          Text(
            '${length(alarm.time.since(asleepBy))} of sleep',
            textScaler: headlineScaler(context),
            textAlign: TextAlign.center,
            style: look.title.copyWith(
              color: _DuskSky.ink,
              fontSize: 28,
              letterSpacing: -.6,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            "if you're asleep by ${clockTime(asleepBy)}",
            textAlign: TextAlign.center,
            style: look.body.copyWith(color: _DuskSky.ink),
          ),
        ],
      ),
    );
  }
}

class _Days extends StatelessWidget {
  const _Days({required this.selected, required this.onToggle});

  final Set<int> selected;
  final ValueChanged<int> onToggle;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (final (index, name) in weekdays.indexed) ...[
        if (index > 0) const SizedBox(width: 4),
        Expanded(
          child: _Day(
            name: name,
            isSelected: selected.contains(index + 1),
            onTap: () => onToggle(index + 1),
          ),
        ),
      ],
    ],
  );
}

class _Day extends StatelessWidget {
  const _Day({
    required this.name,
    required this.isSelected,
    required this.onTap,
  });

  final String name;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return Semantics(
      button: true,
      selected: isSelected,
      label: name,
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: isSelected ? _dim(look) : look.field,
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            height: 48,
            child: Center(
              child: Text(
                name[0],
                textScaler: MediaQuery.textScalerOf(context)
                    .clamp(maxScaleFactor: 1.5),
                style: look.title
                    .sized(17)
                    .copyWith(color: isSelected ? look.signal : look.soft),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GentleSwitch extends StatelessWidget {
  const _GentleSwitch({required this.isOn, required this.onChanged});

  final bool isOn;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return MergeSemantics(
      child: InkWell(
        onTap: () => onChanged(!isOn),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Wake me in light sleep', style: look.body),
                    Text(
                      'Up to ${length(gentleWindow)} early',
                      style: look.label.copyWith(color: look.soft),
                    ),
                  ],
                ),
              ),
              Transform.translate(
                offset: const Offset(4, 0),
                child: Switch.adaptive(
                  value: isOn,
                  activeTrackColor: look.signal,
                  onChanged: onChanged,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SetButton extends StatelessWidget {
  const _SetButton({required this.alarm, required this.onPressed});

  final Alarm alarm;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return FilledButton(
      style: alarm.isOn
          ? FilledButton.styleFrom(
              backgroundColor: _dim(look),
              foregroundColor: look.signal,
            )
          : null,
      onPressed: onPressed,
      child: Text(
        alarm.isOn
            ? 'Turn off ${clockTime(alarm.time)}'
            : 'Set alarm for ${clockTime(alarm.time)}',
      ),
    );
  }
}
