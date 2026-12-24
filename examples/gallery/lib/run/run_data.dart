import 'package:flutter/foundation.dart';

const _metresPerKilometre = 1000;

/// One kilometre of a run, or the shorter piece at its end.
@immutable
class Split {
  const Split({required this.metres, required this.time});

  final int metres;
  final Duration time;

  /// How long a full kilometre takes at this speed.
  Duration get pace => paceOf(metres, time);
}

@immutable
class Run {
  const Run({
    required this.title,
    required this.splits,
    required this.heartRate,
  });

  final String title;
  final List<Split> splits;

  /// Average beats per minute.
  final int heartRate;

  int get metres => splits.fold(0, (sum, split) => sum + split.metres);
  Duration get time =>
      splits.fold(Duration.zero, (sum, split) => sum + split.time);
  Duration get pace => paceOf(metres, time);

  /// The quickest full kilometre. The short piece at the end doesn't compete.
  Split get fastest => splits
      .where((split) => split.metres == _metresPerKilometre)
      .reduce((a, b) => a.time <= b.time ? a : b);
}

/// Where a run stands at one moment.
@immutable
class RunProgress {
  const RunProgress({
    required this.metres,
    required this.time,
    required this.heartRate,
  });

  final double metres;
  final Duration time;
  final int heartRate;

  Duration get pace => paceOf(metres.round(), time);

  /// The next second, run at [metresPerSecond].
  RunProgress tick(double metresPerSecond) => RunProgress(
    metres: metres + metresPerSecond,
    time: time + const Duration(seconds: 1),
    heartRate: heartRate,
  );
}

Duration paceOf(int metres, Duration time) => metres == 0
    ? Duration.zero
    : Duration(
        milliseconds: time.inMilliseconds * _metresPerKilometre ~/ metres,
      );

/// "6.31"
String kilometres(num metres) =>
    (metres / _metresPerKilometre).toStringAsFixed(2);

/// "5:09", or "1:02:40" past the hour.
String clock(Duration time) {
  final seconds = (time.inSeconds % 60).toString().padLeft(2, '0');
  if (time.inHours == 0) return '${time.inMinutes}:$seconds';
  final minutes = (time.inMinutes % 60).toString().padLeft(2, '0');
  return '${time.inHours}:$minutes:$seconds';
}

/// Sample data: the loop around the Copenhagen lakes.
const sampleRun = Run(
  title: 'Around the Lakes',
  heartRate: 156,
  splits: [
    Split(metres: 1000, time: Duration(minutes: 5, seconds: 24)),
    Split(metres: 1000, time: Duration(minutes: 5, seconds: 12)),
    Split(metres: 1000, time: Duration(minutes: 5, seconds: 16)),
    Split(metres: 1000, time: Duration(minutes: 5, seconds: 7)),
    Split(metres: 1000, time: Duration(minutes: 5, seconds: 2)),
    Split(metres: 1000, time: Duration(minutes: 4, seconds: 46)),
    Split(metres: 311, time: Duration(minutes: 1, seconds: 31)),
  ],
);

const sampleProgress = RunProgress(
  metres: 4280,
  time: Duration(minutes: 22, seconds: 24),
  heartRate: 158,
);
