import 'package:flutter/material.dart';

class AppColors {
  // Dark Theme Colors
  static const Color primary = Color(0xFF00BCD4);
  static const Color secondary = Color(0xFF448AFF);
  static const Color accent = Color(0xFFFF9800);
  static const Color background = Color(0xFF121212);
  static const Color surface = Color(0xFF1E1E1E);
  static const Color cardBackground = Color(0xFF2C2C2C);
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFB0B0B0);
  static const Color error = Color(0xFFCF6679);
  static const Color success = Color(0xFF4CAF50);
  static const Color divider = Color(0xFF3A3A3A);
}

class AppConstants {
  static const List<String> marques = [
    'Renault', 'Peugeot', 'Citroën', 'Volkswagen', 'Mercedes',
    'BMW', 'Audi', 'Toyota', 'Honda', 'Ford', 'Opel', 'Fiat',
    'Seat', 'Skoda', 'Hyundai', 'Kia', 'Nissan', 'Mazda'
  ];

  static const List<String> carburants = [
    'Essence', 'Diesel', 'Électrique', 'Hybride', 'GPL'
  ];

  static const List<String> transmissions = [
    'Manuelle', 'Automatique'
  ];

  static const List<String> etats = [
    'Neuf', 'Occasion', 'Bon état', 'À réparer'
  ];
}