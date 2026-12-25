/// Something a neighbor wants to get rid of.
class Lot {
  const Lot(this.name, this.file, this.euros, {this.facts = const []});

  final String name;
  final String file;
  final int euros;

  /// Name and value.
  final List<(String, String)> facts;

  String get asset => 'assets/objects/$file.webp';

  static const cruiser = Lot(
    'Cruiser',
    'skateboard',
    45,
    facts: [
      ('Length', '69 cm'),
      ('Wheels', '60 mm, soft'),
      ('Bearings', 'New in May'),
      ('Pick up', 'Hall 4, till 20:00'),
    ],
  );

  static const bicycle = Lot('City bike', 'red_bicycle', 180);
  static const camera = Lot('Camera', 'camera', 320);
  static const typewriter = Lot('Typewriter', 'typewriter', 95);
}
