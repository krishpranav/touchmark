/// A small precious thing. All three are real, and in the open collection of
/// the Cleveland Museum of Art.
class Treasure {
  const Treasure({
    required this.name,
    required this.made,
    required this.material,
    required this.centimetres,
    required this.file,
  });

  final String name;
  final String made;
  final String material;

  /// How tall it is.
  final double centimetres;
  final String file;

  String get asset => 'assets/objects/$file.webp';

  static const watch = Treasure(
    name: 'Watch, 1813',
    made: 'John Ray and James Montague, England',
    material: 'Gold, silver, pearls, diamonds and enamel',
    centimetres: 8.6,
    file: 'enamel_watch',
  );

  static const painted = Treasure(
    name: 'Painted glass',
    made: 'Germany, 1700s',
    material: 'Enamel on glass',
    centimetres: 10.2,
    file: 'flower_scent_bottle',
  );

  static const green = Treasure(
    name: 'Green glass',
    made: 'Perhaps Mexico',
    material: 'Glass',
    centimetres: 8.4,
    file: 'green_scent_bottle',
  );
}
