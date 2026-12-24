import 'alarm.dart';
import 'night.dart';

const weekdays = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

/// "7 h 20 min", "7 h" or "20 min"
String length(Duration duration) {
  final hours = duration.inHours;
  final minutes = duration.inMinutes % 60;
  return [
    if (hours > 0) '$hours h',
    if (minutes > 0 || hours == 0) '$minutes min',
  ].join(' ');
}

String _twoDigits(int number) => number.toString().padLeft(2, '0');

/// "06:41"
String clock(DateTime moment) =>
    clockTime(ClockTime(moment.hour, moment.minute));

String clockTime(ClockTime time) =>
    '${_twoDigits(time.hour)}:${_twoDigits(time.minute)}';

String nightTitle(Night night, {required bool isLatest}) =>
    isLatest ? 'Last night' : '${weekdays[night.start.weekday - 1]} night';

String comparedWithUsual(Duration asleep, Duration usual) {
  final difference = asleep - usual;
  if (difference == Duration.zero) {
    return 'Exactly your usual ${length(usual)}.';
  }
  final direction = difference.isNegative ? 'less' : 'more';
  return '${length(difference.abs())} $direction than your usual '
      '${length(usual)}.';
}

String wakingsOf(Night night) {
  final wakings = night.wakings;
  if (wakings.isEmpty) return 'You slept straight through.';
  final total = wakings.fold(
    Duration.zero,
    (sum, phase) => sum + phase.duration,
  );
  final times = switch (wakings.length) {
    1 => 'once',
    2 => 'twice',
    final count => '$count times',
  };
  return 'You woke $times, for ${length(total)}'
      '${wakings.length == 1 ? '' : ' in all'}.';
}

/// "Deep for 31 min, from 01:21 to 01:52."
String describePhase(Phase phase) =>
    '${phase.stage.label} for ${length(phase.duration)}, '
    'from ${clock(phase.start)} to ${clock(phase.end)}.';
