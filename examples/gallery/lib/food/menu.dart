import 'package:flutter/foundation.dart';

enum Kind {
  rice('Rice'),
  ramen('Ramen'),
  pho('Pho');

  const Kind(this.label);

  final String label;
}

@immutable
class Dish {
  const Dish({
    required this.id,
    required this.name,
    required this.inside,
    required this.pence,
    required this.kind,
  });

  final String id;
  final String name;

  /// What is in the bowl, as you can see it in the picture.
  final String inside;
  final int pence;
  final Kind kind;

  /// Shot from straight above and cropped to the rim.
  String get picture => 'assets/food/$id.jpg';
}

enum BowlSize {
  regular('Regular', 0),
  large('Large', 250);

  const BowlSize(this.label, this.extraPence);

  final String label;
  final int extraPence;
}

enum Extra {
  egg('Soft egg', 120),
  greens('Extra greens', 150),
  chilli('Chilli oil', 60);

  const Extra(this.label, this.pence);

  final String label;
  final int pence;
}

/// "£12.50"
String pounds(int pence) =>
    '£${pence ~/ 100}.${(pence % 100).toString().padLeft(2, '0')}';

/// Sample data.
const menu = [
  Dish(
    id: 'bibimbap',
    name: 'Bibimbap',
    inside: 'Beef, fried egg, spinach, carrot and courgette on rice',
    pence: 1250,
    kind: Kind.rice,
  ),
  Dish(
    id: 'miso_ramen',
    name: 'Miso ramen',
    inside: 'Chicken, soft egg, sweetcorn and bamboo shoots',
    pence: 1150,
    kind: Kind.ramen,
  ),
  Dish(
    id: 'pho',
    name: 'Beef pho',
    inside: 'Rare beef, flat noodles, coriander',
    pence: 1100,
    kind: Kind.pho,
  ),
  Dish(
    id: 'corn_ramen',
    name: 'Corn ramen',
    inside: 'Pork, butter, sweetcorn, seaweed',
    pence: 1200,
    kind: Kind.ramen,
  ),
  Dish(
    id: 'jeju',
    name: 'Jeju pork rice',
    inside: 'Pork, purple cabbage, chilli paste',
    pence: 1150,
    kind: Kind.rice,
  ),
];
