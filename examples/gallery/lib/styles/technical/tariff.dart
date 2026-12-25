import 'package:flutter/foundation.dart';

/// A day of electricity prices, one for each half hour. Sample data.
@immutable
class Tariff {
  const Tariff(this.prices);

  /// Pence for a kilowatt-hour, from midnight on.
  final List<double> prices;

  static const slotMinutes = 30;

  static const sample = Tariff([
    11.8, 11.2, 10.9, 10.4, 10.1, 9.8, 9.9, 10.3, 11.0, 12.1, 13.6, 15.2, //
    18.9, 21.4, 22.8, 22.1, 19.6, 17.3, 15.4, 14.2, 12.7, 11.1, 9.6, 8.4, //
    7.5, 6.9, 6.7, 6.8, 7.4, 8.8, 11.3, 15.8, 24.6, 28.9, 31.2, 30.4, //
    27.8, 23.5, 20.1, 18.2, 16.9, 15.7, 14.8, 14.1, 13.4, 12.9, 12.4, 12.0, //
  ]);

  double get dearest => prices.reduce((a, b) => a > b ? a : b);

  /// The first slot of the cheapest [length] slots in a row from [from] on.
  int cheapest({required int from, required int length}) {
    var best = from;
    for (var start = from; start + length <= prices.length; start++) {
      if (_sum(start, length) < _sum(best, length)) best = start;
    }
    return best;
  }

  double _sum(int from, int length) =>
      prices.skip(from).take(length).fold(0, (sum, price) => sum + price);

  double average(int from, int length) => _sum(from, length) / length;

  static int slotAt(DateTime time) =>
      (time.hour * 60 + time.minute) ~/ slotMinutes;

  /// "13:00", the moment [slot] begins.
  static String timeOf(int slot) {
    final minutes = slot * slotMinutes;
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(minutes ~/ 60 % 24)}:${two(minutes % 60)}';
  }
}

/// Something that can wait for a cheap hour.
@immutable
class Load {
  const Load(this.name, this.kilowattHours);

  final String name;
  final double kilowattHours;

  static const all = [
    Load('Dishwasher', 1.2),
    Load('Washing', .9),
    Load('Car, to 80%', 22),
  ];

  /// "8p", or "£1.50" from a pound on.
  String costAt(double pence) {
    final cost = kilowattHours * pence;
    return cost < 100
        ? '${cost.round()}p'
        : '£${(cost / 100).toStringAsFixed(2)}';
  }
}

/// What one circuit of the house draws now, and has drawn since midnight.
@immutable
class Circuit {
  const Circuit(this.name, this.watts, this.hours);

  final String name;
  final int watts;

  /// Kilowatt-hours for each hour of today so far.
  final List<double> hours;

  double get today => hours.fold(0, (sum, hour) => sum + hour);

  static const all = [
    Circuit('Heat pump', 1140, [
      .9, .8, .8, .8, .9, 1.2, 1.4, 1.3, 1.2, 1.1, //
    ]),
    Circuit('Kitchen', 620, [.1, .1, .1, .1, .1, .1, .3, 1.1, .7, .6]),
    Circuit('Hot water', 0, [0, 0, 0, 1.4, 1.5, .4, 0, 0, 0, 0]),
    Circuit('Office', 184, [0, 0, 0, 0, 0, 0, 0, .1, .2, .2]),
    Circuit('Fridge', 92, [.1, .1, .1, .1, .1, .1, .1, .1, .1, .1]),
    Circuit('Lights', 46, [0, 0, 0, 0, 0, .1, .2, .2, .1, .1]),
    Circuit('Television', 0, [.1, 0, 0, 0, 0, 0, 0, .1, .1, 0]),
    Circuit('Dishwasher', 0, [0, 0, .5, .4, 0, 0, 0, 0, 0, 0]),
  ];

  static int get total => all.fold(0, (sum, circuit) => sum + circuit.watts);
}

/// "1,140".
String grouped(int number) =>
    number.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+$)'), (_) => ',');
