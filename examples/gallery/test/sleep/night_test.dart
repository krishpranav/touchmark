import 'package:flutter_test/flutter_test.dart';
import 'package:touchmark_gallery/sleep/alarm.dart';
import 'package:touchmark_gallery/sleep/night.dart';
import 'package:touchmark_gallery/sleep/words.dart';

void main() {
  final night = Night.from(DateTime(2026, 1, 5, 23), const [
    (Stage.awake, 10),
    (Stage.light, 50),
    (Stage.awake, 5),
    (Stage.deep, 55),
  ]);

  test('phases lie end to end and cross midnight', () {
    expect(night.end, DateTime(2026, 1, 6, 1));
    expect(night.phases[2].start, DateTime(2026, 1, 6));
  });

  test('time asleep leaves out time awake', () {
    expect(night.asleep, const Duration(minutes: 105));
    expect(night.spent(Stage.awake), const Duration(minutes: 15));
  });

  test('falling asleep does not count as waking', () {
    expect(night.wakings.single.duration, const Duration(minutes: 5));
  });

  test('a night without sleep has no wakings', () {
    final sleepless = Night.from(DateTime(2026), const [(Stage.awake, 60)]);
    expect(sleepless.wakings, isEmpty);
  });

  test('finds the phase under a finger, also past the edges', () {
    expect(night.phaseAt(.2).stage, Stage.light);
    expect(night.phaseAt(-1).stage, Stage.awake);
    expect(night.phaseAt(2).stage, Stage.deep);
  });

  test('stages add up to the whole night in every sample', () {
    for (final sample in sampleNights) {
      final total = Stage.values.fold(
        Duration.zero,
        (sum, stage) => sum + sample.spent(stage),
      );
      expect(total, sample.inBed);
    }
  });

  test('says lengths the way people do', () {
    expect(length(const Duration(hours: 7, minutes: 20)), '7 h 20 min');
    expect(length(const Duration(hours: 7)), '7 h');
    expect(length(Duration.zero), '0 min');
  });

  test('compares with the usual night in both directions', () {
    const usual = Duration(hours: 7);
    expect(
      comparedWithUsual(const Duration(hours: 6, minutes: 30), usual),
      '30 min less than your usual 7 h.',
    );
    expect(
      comparedWithUsual(const Duration(hours: 8), usual),
      '1 h more than your usual 7 h.',
    );
    expect(comparedWithUsual(usual, usual), 'Exactly your usual 7 h.');
  });

  test('describes wakings, one, several and none', () {
    expect(wakingsOf(night), 'You woke once, for 5 min.');
    expect(wakingsOf(sampleNights.last), 'You woke twice, for 8 min in all.');
    final calm = Night.from(DateTime(2026), const [(Stage.light, 60)]);
    expect(wakingsOf(calm), 'You slept straight through.');
  });

  test('names older nights by their weekday', () {
    expect(nightTitle(night, isLatest: true), 'Last night');
    expect(nightTitle(night, isLatest: false), 'Monday night');
  });

  test('sleep before an alarm runs past midnight', () {
    expect(
      const ClockTime(6, 30).since(const ClockTime(23, 15)),
      const Duration(hours: 7, minutes: 15),
    );
  });

  test('toggling a day twice brings it back', () {
    final without = sampleAlarm.toggleDay(DateTime.monday);
    expect(without.days, isNot(contains(DateTime.monday)));
    expect(without.toggleDay(DateTime.monday).days, sampleAlarm.days);
  });
}
