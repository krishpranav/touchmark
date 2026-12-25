/// A line on the diner's menu.
class Burger {
  const Burger(this.name, this.detail, this.cents);

  final String name;
  final String detail;
  final int cents;

  static const menu = [
    Burger('Classic', 'Cheddar, pickles, onion', 950),
    Burger('Double', 'Two patties, more cheddar', 1250),
    Burger('Hot one', 'Jalapeños and chili jam', 1100),
  ];
}

String dollars(int cents) => '\$${(cents / 100).toStringAsFixed(2)}';
