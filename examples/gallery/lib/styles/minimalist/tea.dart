/// The teas on the shelf. Sample data.
class Tea {
  const Tea(this.name, {required this.steep, required this.degrees});

  final String name;
  final Duration steep;
  final int degrees;

  static const shelf = [
    Tea('Sencha', steep: Duration(minutes: 3), degrees: 70),
    Tea('Assam', steep: Duration(minutes: 4), degrees: 95),
    Tea('Oolong', steep: Duration(minutes: 5), degrees: 85),
    Tea('Genmaicha', steep: Duration(minutes: 2), degrees: 80),
    Tea('Mint', steep: Duration(minutes: 7), degrees: 100),
  ];
}

/// "2:41", rounded up, so it reaches 0:00 when the tea is ready.
String clockOf(Duration left) {
  final seconds = (left.inMilliseconds / 1000).ceil().clamp(0, 3599);
  return '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
}

/// The same for a screen reader: "2 minutes 41 seconds".
String spokenTime(Duration left) {
  final seconds = (left.inMilliseconds / 1000).ceil().clamp(0, 3599);
  String count(int n, String unit) => '$n $unit${n == 1 ? '' : 's'}';
  return [
    if (seconds >= 60) count(seconds ~/ 60, 'minute'),
    if (seconds % 60 > 0 || seconds == 0) count(seconds % 60, 'second'),
  ].join(' ');
}
