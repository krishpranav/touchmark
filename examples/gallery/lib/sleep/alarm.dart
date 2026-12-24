import 'package:flutter/foundation.dart';

const _minutesPerDay = Duration.minutesPerDay;

/// A time on the clock, without a date.
@immutable
class ClockTime {
  const ClockTime(this.hour, this.minute);

  final int hour;
  final int minute;

  int get _minutes => hour * Duration.minutesPerHour + minute;

  /// How long from [earlier] until this time next comes around.
  Duration since(ClockTime earlier) =>
      Duration(minutes: (_minutes - earlier._minutes) % _minutesPerDay);
}

@immutable
class Alarm {
  const Alarm({
    required this.time,
    required this.days,
    this.isGentle = true,
    this.isOn = false,
  });

  final ClockTime time;

  /// [DateTime.monday] to [DateTime.sunday].
  final Set<int> days;

  /// Whether it may ring a little early, while sleep is light.
  final bool isGentle;
  final bool isOn;

  Alarm toggleDay(int day) => copyWith(
    days: days.contains(day) ? days.difference({day}) : {...days, day},
  );

  Alarm copyWith({
    ClockTime? time,
    Set<int>? days,
    bool? isGentle,
    bool? isOn,
  }) => Alarm(
    time: time ?? this.time,
    days: days ?? this.days,
    isGentle: isGentle ?? this.isGentle,
    isOn: isOn ?? this.isOn,
  );
}

/// How early a gentle alarm may ring.
const gentleWindow = Duration(minutes: 20);

/// Sample data: when this sleeper usually drops off.
const sampleAsleepBy = ClockTime(23, 15);

const sampleAlarm = Alarm(
  time: ClockTime(6, 30),
  days: {
    DateTime.monday,
    DateTime.tuesday,
    DateTime.wednesday,
    DateTime.thursday,
    DateTime.friday,
  },
);
