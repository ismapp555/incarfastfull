
import 'package:flutter/material.dart';

class VehicleType {
  final String name;
  final String imagePath; // Changed from IconData
  final double estimatedPrice;
  final int capacity;
  final Color color; // Added color property

  const VehicleType({
    required this.name,
    required this.imagePath,
    required this.estimatedPrice,
    required this.capacity,
    required this.color,
  });
}

