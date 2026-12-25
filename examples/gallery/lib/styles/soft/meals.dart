/// One day of a cat's food.
class DayOfMeals {
  const DayOfMeals(this.name, this.grams);

  final String name;
  final int grams;

  String get letter => name[0];

  /// What the vet said.
  static const plan = 170;

  static const week = [
    DayOfMeals('Friday', 165),
    DayOfMeals('Saturday', 205),
    DayOfMeals('Sunday', 190),
    DayOfMeals('Monday', 150),
    DayOfMeals('Tuesday', 170),
    DayOfMeals('Wednesday', 175),
    DayOfMeals('Thursday', 95),
  ];

  /// How far from the plan, in words.
  String get verdict => switch (grams - plan) {
    0 => 'Just what the vet said.',
    > 0 => '${grams - plan} g more than planned.',
    _ => '${plan - grams} g less than planned.',
  };
}
