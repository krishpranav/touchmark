import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../look/parts.dart' show clockOn;
import '../look/look.dart';
import '../styles/sporty/sporty.dart';
import 'city_map.dart';
import 'map_view.dart';
import 'run_data.dart';

/// A run in progress: how far, how long, how fast, and where on the loop.
class LiveScreen extends StatefulWidget {
  const LiveScreen({
    super.key,
    required this.map,
    required this.onFinish,
    this.start = sampleProgress,
  });

  final CityMap map;
  final RunProgress start;
  final VoidCallback onFinish;

  @override
  State<LiveScreen> createState() => _LiveScreenState();
}

class _LiveScreenState extends State<LiveScreen> {
  static const _sampleSpeed = 3.3; // metres per second

  late RunProgress _progress = widget.start;
  Timer? _timer;

  bool get _isRunning => _timer != null;

  @override
  void initState() {
    super.initState();
    _run();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _run() => _timer = Timer.periodic(
    const Duration(seconds: 1),
    (_) => setState(() => _progress = _progress.tick(_sampleSpeed)),
  );

  void _toggle() {
    HapticFeedback.mediumImpact();
    setState(() {
      if (_isRunning) {
        _timer?.cancel();
        _timer = null;
      } else {
        _run();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return AnnotatedRegion(
      value: clockOn(look.field),
      child: Scaffold(
        // Glanced at mid-stride: the figures are already the height of a thumb,
        // so large text grows the words and leaves the figures alone.
        body: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.35,
          child: Stack(
            fit: StackFit.expand,
            children: [
              MapView(
                map: widget.map,
                place: _LiveLayout.placeMap,
                metresRun: _progress.metres,
              ),
              SafeArea(
                minimum: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: look.margin),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: _Figures(progress: _progress)),
                      const SizedBox(height: 20),
                      _Controls(
                        isRunning: _isRunning,
                        onToggle: _toggle,
                        onFinish: widget.onFinish,
                      ),
                      const SizedBox(height: 8),
                      Center(
                        child: Text(
                          'Map © OpenStreetMap contributors',
                          style: look.label.sized(12),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The lakes take the right of the screen and the figures the left, on every
/// phone.
abstract final class _LiveLayout {
  static const _routeHeight = 3010.0; // metres, end to end
  static const _routeWidth = 500.0;
  static const _edge = 22.0;
  static const _top = 72.0;
  static const _bottom = 150.0;

  static MapPlacement placeMap(Size size) {
    final scale = (size.height - _top - _bottom) / _routeHeight;
    return MapPlacement(
      center: Offset(
        size.width - _edge - _routeWidth * scale / 2,
        _top + (size.height - _top - _bottom) / 2,
      ),
      scale: scale,
    );
  }

  /// How much of the width the figures may use.
  static double figuresWidth(Size screen, double margin) =>
      screen.width - margin * 2 - _edge - _routeWidth * placeMap(screen).scale;
}

class _Figures extends StatelessWidget {
  const _Figures({required this.progress});

  final RunProgress progress;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: _LiveLayout.figuresWidth(
      MediaQuery.sizeOf(context),
      Look.of(context).margin,
    ),
    child: LayoutBuilder(
      builder: (context, box) {
        // Everything keeps its proportions on a shorter phone.
        final unit = box.maxHeight / 640;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 14 * unit),
            _Figure(
              value: kilometres(progress.metres),
              label: 'kilometres',
              size: 236 * unit,
            ),
            const Spacer(),
            _Figure(
              value: clock(progress.time),
              label: 'time',
              size: 106 * unit,
            ),
            SizedBox(height: 20 * unit),
            _Figure(
              value: clock(progress.pace),
              label: 'per kilometre',
              size: 106 * unit,
            ),
            SizedBox(height: 20 * unit),
            _Figure(
              value: '${progress.heartRate}',
              label: 'heart rate',
              size: 106 * unit,
            ),
          ],
        );
      },
    ),
  );
}

class _Figure extends StatelessWidget {
  const _Figure({required this.value, required this.label, required this.size});

  final String value;
  final String label;
  final double size;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Transform.translate(
              // Digits carry air on their left; the words below them don't.
              offset: Offset(size * -.02, 0),
              child: Text(
                value,
                style: Sporty.figure(size),
                textScaler: TextScaler.noScaling,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(label, style: look.body),
        ],
      ),
    );
  }
}

class _Controls extends StatelessWidget {
  const _Controls({
    required this.isRunning,
    required this.onToggle,
    required this.onFinish,
  });

  final bool isRunning;
  final VoidCallback onToggle;
  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return Row(
      children: [
        Expanded(
          child: FilledButton(
            onPressed: onToggle,
            child: Text(isRunning ? 'Pause' : 'Resume'),
          ),
        ),
        // Finishing takes two steps, so a stray thumb can't end a run.
        if (!isRunning) ...[
          const SizedBox(width: 10),
          Expanded(
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: look.signal,
                foregroundColor: look.onSignal,
              ),
              onPressed: onFinish,
              child: const Text('Finish'),
            ),
          ),
        ],
      ],
    );
  }
}
