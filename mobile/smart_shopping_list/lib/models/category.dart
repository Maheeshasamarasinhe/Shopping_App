import 'package:flutter/material.dart';

class Category {
  final String id;
  final String name;
  final String icon;
  final String color;
  final int sortOrder;

  Category({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    this.sortOrder = 0,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'icon': icon,
      'color': color,
      'sort_order': sortOrder,
    };
  }

  factory Category.fromMap(Map<String, dynamic> map) {
    return Category(
      id: map['id'] as String,
      name: map['name'] as String,
      icon: map['icon'] as String,
      color: map['color'] as String,
      sortOrder: map['sort_order'] as int? ?? 0,
    );
  }

  Color get colorValue => Color(int.parse(color.replaceFirst('#', '0xFF')));

  IconData get iconData {
    switch (icon) {
      case 'dairy':
        return Icons.egg_outlined;
      case 'produce':
        return Icons.apple;
      case 'meat':
        return Icons.set_meal;
      case 'bakery':
        return Icons.bakery_dining;
      case 'frozen':
        return Icons.ac_unit;
      case 'beverages':
        return Icons.local_drink;
      case 'snacks':
        return Icons.cookie;
      case 'household':
        return Icons.cleaning_services;
      case 'personal':
        return Icons.face;
      case 'other':
      default:
        return Icons.category;
    }
  }

  static List<Category> defaultCategories = [
    Category(id: '1', name: 'Dairy & Eggs', icon: 'dairy', color: '#FFE082', sortOrder: 1),
    Category(id: '2', name: 'Fruits & Vegetables', icon: 'produce', color: '#A5D6A7', sortOrder: 2),
    Category(id: '3', name: 'Meat & Seafood', icon: 'meat', color: '#EF9A9A', sortOrder: 3),
    Category(id: '4', name: 'Bakery', icon: 'bakery', color: '#FFCC80', sortOrder: 4),
    Category(id: '5', name: 'Frozen Foods', icon: 'frozen', color: '#81D4FA', sortOrder: 5),
    Category(id: '6', name: 'Beverages', icon: 'beverages', color: '#CE93D8', sortOrder: 6),
    Category(id: '7', name: 'Snacks', icon: 'snacks', color: '#FFAB91', sortOrder: 7),
    Category(id: '8', name: 'Household', icon: 'household', color: '#B0BEC5', sortOrder: 8),
    Category(id: '9', name: 'Personal Care', icon: 'personal', color: '#F48FB1', sortOrder: 9),
    Category(id: '10', name: 'Other', icon: 'other', color: '#90A4AE', sortOrder: 10),
  ];
}
