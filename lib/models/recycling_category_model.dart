import 'package:flutter/material.dart';

class RecyclingCategory {
  final String id;
  final String name;
  final String shortDescription;
  final String description;
  final int pointsPerKg;
  final IconData icon;

  /// Background tint for the category thumbnail (soft green or soft yellow).
  final Color tint;
  final List<String> acceptedExamples;
  final List<String> notAccepted;
  final List<String> preparation;

  /// Estimated kg of CO2 avoided per kg recycled; used for impact figures.
  final double co2PerKg;

  const RecyclingCategory({
    required this.id,
    required this.name,
    required this.shortDescription,
    required this.description,
    required this.pointsPerKg,
    required this.icon,
    required this.tint,
    required this.acceptedExamples,
    required this.notAccepted,
    required this.preparation,
    required this.co2PerKg,
  });
}
