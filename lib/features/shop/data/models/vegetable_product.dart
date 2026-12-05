import 'package:flutter/material.dart';

class VegetableProduct {
  const VegetableProduct({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.price,
    required this.unit,
    required this.emoji,
    required this.tint,
    required this.rating,
  });

  final String id;
  final String name;
  final String description;
  final String category;
  final double price;
  final String unit;
  final String emoji;
  final Color tint;
  final double rating;
}
