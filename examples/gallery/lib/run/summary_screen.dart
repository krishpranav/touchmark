import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../look/parts.dart' show clockOn, headlineScaler;
import '../look/look.dart';
import '../styles/sporty/sporty.dart';
import 'city_map.dart';
import 'map_view.dart';
import 'run_data.dart';

/// A finished run: the loop, the three figures, and every kilometre.
///
/// It is over, so field and ink change places below the map.
class SummaryScreen extends StatefulWidget {
  const SummaryScreen({super.key, required this.map, required this.run});

  final CityMap map;
  final Run run;

  @override
  State<SummaryScreen> createState() => _SummaryScreenState();
}

class _SummaryScreenState extends State<SummaryScreen> {
  static const _fade = 14.0;

  bool _isSaved = false;

  void _save() {
    HapticFeedback.lightImpact();
    setState(() => _isSaved = true);
  }

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return AnnotatedRegion(
      value: clockOn(look.field),
      child: Scaffold(
        backgroundColor: look.ink,
        body: Column(
          children: [
            Expanded(
              child: Stack(
                children: [
                  ListView(
                    padding: const EdgeInsets.only(bottom: _fade),
                    children: [
                      _Banner(map: widget.map),
                      _Results(run: widget.run),
                    ],
                  ),
                  const Positioned.fill(top: null, child: _Fade(height: _fade)),
                ],
              ),
            ),
            SafeArea(
              top: false,
              minimum: const EdgeInsets.only(bottom: 16),
              child: Padding(
                padding: EdgeInsets.fromLTRB(look.margin, 4, look.margin, 0),
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    minimumSize: Size.fromHeight(look.controlHeight),
                    backgroundColor: look.field,
                    foregroundColor: look.ink,
                    disabledBackgroundColor: _raised(look),
                    disabledForegroundColor: look.field,
                  ),
                  onPressed: _isSaved ? null : _save,
                  child: Text(_isSaved ? 'Saved' : 'Save run'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The bar of a kilometre, on the ink that fills this screen.
Color _raised(Look look) => Color.lerp(look.ink, look.field, .16)!;

/// Lets the list slip away under the button instead of being cut off.
class _Fade extends StatelessWidget {
  const _Fade({required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return IgnorePointer(
      child: Container(
        height: height,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [look.ink, look.ink.withValues(alpha: 0)],
          ),
        ),
      ),
    );
  }
}

class _Results extends StatelessWidget {
  const _Results({required this.run});

  final Run run;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(look.margin, 24, look.margin, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Transform.translate(
            offset: const Offset(-5, 0), // The 6 carries air on its left.
            child: _Distance(metres: run.metres),
          ),
          const SizedBox(height: 22),
          _Totals(run: run),
          const SizedBox(height: 22),
          MediaQuery.withClampedTextScaling(
            maxScaleFactor: 1.5,
            child: Splits(run: run),
          ),
        ],
      ),
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({required this.map});

  static const _height = 226.0;
  static const _routeLength = 3010.0; // metres, end to end

  final CityMap map;

  static MapPlacement _place(Size size, double margin) => MapPlacement(
    center: Offset(size.width / 2, size.height * .6),
    scale: (size.width - margin * 2) / _routeLength,
    quarterTurns: -1,
  );

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return Semantics(
      image: true,
      label: 'Map of the run, one loop around the lakes',
      child: SizedBox(
        height: _height,
        child: Stack(
          fit: StackFit.expand,
          children: [
            MapView(
              map: map,
              place: (size) => _place(size, look.margin),
              routeWidth: 5,
            ),
            Positioned(
              right: look.margin,
              bottom: 8,
              child: Text('© OpenStreetMap', style: look.label.sized(12)),
            ),
          ],
        ),
      ),
    );
  }
}

class _Distance extends StatelessWidget {
  const _Distance({required this.metres});

  final int metres;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return MergeSemantics(
      child: FittedBox(
        fit: BoxFit.fitWidth,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              kilometres(metres),
              style: Sporty.figure(260).copyWith(color: look.field),
              textScaler: TextScaler.noScaling,
            ),
            const SizedBox(width: 10),
            Text(
              'km',
              style: Sporty.figure(92).copyWith(color: look.field),
              textScaler: TextScaler.noScaling,
            ),
          ],
        ),
      ),
    );
  }
}

class _Totals extends StatelessWidget {
  const _Totals({required this.run});

  final Run run;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.spaceBetween,
    spacing: 16,
    runSpacing: 18,
    children: [
      _Total(value: clock(run.time), label: 'time'),
      _Total(value: clock(run.pace), label: 'per kilometre'),
      _Total(value: '${run.heartRate}', label: 'heart rate'),
    ],
  );
}

class _Total extends StatelessWidget {
  const _Total({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: Sporty.figure(56)
                .copyWith(color: look.isDark ? look.field : look.signal),
            textScaler: headlineScaler(context),
          ),
          const SizedBox(height: 4),
          Text(label, style: look.body.copyWith(color: look.field)),
        ],
      ),
    );
  }
}

/// One bar per kilometre. Length is speed, counted from zero.
class Splits extends StatelessWidget {
  const Splits({super.key, required this.run});

  final Run run;

  @override
  Widget build(BuildContext context) {
    final fastest = run.fastest;
    final best = run.splits
        .map((split) => split.pace)
        .reduce((a, b) => a <= b ? a : b);
    return Column(
      children: [
        for (final (index, split) in run.splits.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: _SplitBar(
              label: split.metres == 1000
                  ? '${index + 1}'
                  : kilometres(run.metres),
              pace: split.pace,
              share: best.inMilliseconds / split.pace.inMilliseconds,
              isFastest: identical(split, fastest),
            ),
          ),
      ],
    );
  }
}

class _SplitBar extends StatelessWidget {
  const _SplitBar({
    required this.label,
    required this.pace,
    required this.share,
    required this.isFastest,
  });

  final String label;
  final Duration pace;

  /// Of the full width, from 0 to 1.
  final double share;
  final bool isFastest;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return MergeSemantics(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          SizedBox(
            width: 40 * MediaQuery.textScalerOf(context).scale(1),
            child: Text(label, style: look.body.copyWith(color: look.field)),
          ),
          Expanded(
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: share,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: isFastest ? look.field : _raised(look),
                  borderRadius: const BorderRadius.all(Radius.circular(5)),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 5.5, 12, 5.5),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        clock(pace),
                        style: Sporty.figure(27)
                            .copyWith(color: isFastest ? look.ink : look.field),
                      ),
                      const Spacer(),
                      if (isFastest) Text('Fastest', style: look.body),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
