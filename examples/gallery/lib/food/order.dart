import 'package:flutter/foundation.dart';

import 'menu.dart';

/// A dish the way someone wants it, and how many.
@immutable
class OrderLine {
  const OrderLine({
    required this.dish,
    this.size = BowlSize.regular,
    this.extras = const {},
    this.quantity = 1,
  });

  final Dish dish;
  final BowlSize size;
  final Set<Extra> extras;
  final int quantity;

  int get pence =>
      quantity *
      (dish.pence +
          size.extraPence +
          extras.fold(0, (sum, extra) => sum + extra.pence));

  /// "Large, soft egg", or empty for the bowl as it comes.
  String get choices => [
    if (size != BowlSize.regular) size.label,
    for (final (index, extra) in extras.indexed)
      index == 0 && size == BowlSize.regular
          ? extra.label
          : extra.label.toLowerCase(),
  ].join(', ');

  bool isSameBowl(OrderLine other) =>
      dish.id == other.dish.id &&
      size == other.size &&
      setEquals(extras, other.extras);

  OrderLine copyWith({BowlSize? size, Set<Extra>? extras, int? quantity}) =>
      OrderLine(
        dish: dish,
        size: size ?? this.size,
        extras: extras ?? this.extras,
        quantity: quantity ?? this.quantity,
      );
}

@immutable
class Order {
  const Order([this.lines = const []]);

  final List<OrderLine> lines;

  bool get isEmpty => lines.isEmpty;
  int get bowls => lines.fold(0, (sum, line) => sum + line.quantity);
  int get pence => lines.fold(0, (sum, line) => sum + line.pence);

  /// Two of the same bowl become one line.
  Order add(OrderLine added) {
    final isNew = !lines.any(added.isSameBowl);
    return Order([
      for (final line in lines)
        line.isSameBowl(added)
            ? line.copyWith(quantity: line.quantity + added.quantity)
            : line,
      if (isNew) added,
    ]);
  }

  Order remove(OrderLine removed) => Order([
    for (final line in lines)
      if (!line.isSameBowl(removed)) line,
  ]);
}

class OrderStore extends ValueNotifier<Order> {
  OrderStore([super.order = const Order()]);

  void add(OrderLine line) => value = value.add(line);
  void remove(OrderLine line) => value = value.remove(line);
}
