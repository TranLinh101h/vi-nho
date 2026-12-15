import 'package:flutter/material.dart';

import '../l10n/localization.dart';

enum Category {
  rent(Icons.home_outlined, 0xfff8d9cc),
  food(Icons.restaurant, 0xffdce9d8),
  shopping(Icons.shopping_bag_outlined, 0xfff8d9cc),
  transport(Icons.directions_car_outlined, 0xffdce9d8),
  bills(Icons.receipt_long_outlined, 0xfff8d9cc),
  health(Icons.favorite_border, 0xffdce9d8),
  entertainment(Icons.sports_esports_outlined, 0xfff8d9cc),
  other(Icons.category_outlined, 0xffeee7de);

  const Category(this.icon, this.tint);
  final IconData icon;
  final int tint;

  String label(AppLocalizations strings) => switch (this) {
    rent => strings.catRent,
    food => strings.catFood,
    shopping => strings.catShopping,
    transport => strings.catTransport,
    bills => strings.catBills,
    health => strings.catHealth,
    entertainment => strings.catEntertainment,
    other => strings.catOther,
  };

  static Category fromId(String id) =>
      values.firstWhere((category) => category.name == id, orElse: () => other);
}
