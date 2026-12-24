import 'package:flutter/foundation.dart';

/// From most awake to most asleep, the way a sleep chart stacks them.
enum Stage {
  awake('Awake'),
  rem('REM'),
  light('Light'),
  deep('Deep');

  const Stage(this.label);

  final String label;
}

/// One stretch of a single stage.
@immutable
class Phase {
  const Phase({
    required this.stage,
    required this.start,
    required this.duration,
  });

  final Stage stage;
  final DateTime start;
  final Duration duration;

  DateTime get end => start.add(duration);
}

@immutable
class Night {
  const Night({required this.start, required this.phases});

  /// Lays [minutes] end to end from [start].
  factory Night.from(DateTime start, List<(Stage, int)> minutes) {
    final phases = <Phase>[];
    var at = start;
    for (final (stage, length) in minutes) {
      final phase = Phase(
        stage: stage,
        start: at,
        duration: Duration(minutes: length),
      );
      phases.add(phase);
      at = phase.end;
    }
    return Night(start: start, phases: List.unmodifiable(phases));
  }

  final DateTime start;
  final List<Phase> phases;

  DateTime get end => phases.last.end;
  Duration get inBed => end.difference(start);
  Duration get asleep => inBed - spent(Stage.awake);

  Duration spent(Stage stage) => phases
      .where((phase) => phase.stage == stage)
      .fold(Duration.zero, (sum, phase) => sum + phase.duration);

  /// Every time you were awake between falling asleep and getting up.
  List<Phase> get wakings {
    final first = phases.indexWhere((phase) => phase.stage != Stage.awake);
    final last = phases.lastIndexWhere((phase) => phase.stage != Stage.awake);
    if (first < 0) return const [];
    return [
      for (final phase in phases.sublist(first, last))
        if (phase.stage == Stage.awake) phase,
    ];
  }

  /// The phase at [share] of the night, from 0 at its start to 1 at its end.
  Phase phaseAt(double share) {
    final moment = start.add(inBed * share.clamp(0, 1));
    return phases.lastWhere(
      (phase) => !phase.start.isAfter(moment),
      orElse: () => phases.first,
    );
  }

  /// Where [moment] falls in the night, from 0 to 1.
  double shareOf(DateTime moment) =>
      moment.difference(start).inSeconds / inBed.inSeconds;
}

/// Sample data, oldest night first.
final sampleNights = List<Night>.unmodifiable([
  Night.from(DateTime(2026, 12, 21, 23, 48), const [
    (Stage.awake, 16),
    (Stage.light, 26),
    (Stage.deep, 33),
    (Stage.light, 41),
    (Stage.rem, 14),
    (Stage.light, 37),
    (Stage.awake, 11),
    (Stage.light, 32),
    (Stage.deep, 19),
    (Stage.light, 46),
    (Stage.rem, 27),
    (Stage.awake, 6),
    (Stage.light, 52),
    (Stage.rem, 31),
  ]),
  Night.from(DateTime(2026, 12, 22, 23, 21), const [
    (Stage.awake, 7),
    (Stage.light, 15),
    (Stage.deep, 47),
    (Stage.light, 29),
    (Stage.rem, 17),
    (Stage.light, 43),
    (Stage.deep, 26),
    (Stage.light, 36),
    (Stage.rem, 29),
    (Stage.awake, 4),
    (Stage.light, 58),
    (Stage.rem, 37),
    (Stage.light, 21),
  ]),
  Night.from(DateTime(2026, 12, 23, 23, 4), const [
    (Stage.awake, 9),
    (Stage.light, 18),
    (Stage.deep, 42),
    (Stage.light, 22),
    (Stage.rem, 12),
    (Stage.light, 34),
    (Stage.deep, 31),
    (Stage.light, 26),
    (Stage.rem, 20),
    (Stage.awake, 5),
    (Stage.light, 38),
    (Stage.deep, 14),
    (Stage.light, 40),
    (Stage.rem, 31),
    (Stage.awake, 3),
    (Stage.light, 44),
    (Stage.rem, 38),
    (Stage.light, 30),
  ]),
]);

/// What this sleeper gets on most nights.
const sampleUsual = Duration(hours: 6, minutes: 55);
