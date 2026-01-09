import 'package:flutter/material.dart';

/// App color palette based on PRD-003 design system
class AppColors {
  AppColors._();

  // Primary Colors (Medical Blue - trust, professionalism)
  static const Color primary = Color(0xFF1976D2); // Blue 700
  static const Color primaryLight = Color(0xFF63A4FF);
  static const Color primaryDark = Color(0xFF004BA0);

  // Secondary Colors (Medical Green - health, safety)
  static const Color secondary = Color(0xFF4CAF50); // Green 500
  static const Color secondaryLight = Color(0xFF80E27E);
  static const Color secondaryDark = Color(0xFF087F23);

  // Semantic Colors
  static const Color success = Color(0xFF4CAF50); // Green
  static const Color warning = Color(0xFFFFA726); // Orange
  static const Color error = Color(0xFFEF5350); // Red
  static const Color info = Color(0xFF42A5F5); // Light Blue

  // Clinical Status Colors
  static const Color normal = Color(0xFF66BB6A); // Safe range
  static const Color observe = Color(0xFFFFA726); // Watch closely
  static const Color treatmentNeeded = Color(0xFFEF5350); // Action required
  static const Color critical = Color(0xFFB71C1C); // Emergency

  // Chart Colors (for nomogram)
  static const Color chartLow = Color(0xFF66BB6A);
  static const Color chartMedium = Color(0xFFFFA726);
  static const Color chartHigh = Color(0xFFEF5350);

  // Neutral Colors
  static const Color background = Color(0xFFF5F5F5);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color textPrimary = Color(0xFF212121);
  static const Color textSecondary = Color(0xFF757575);
  static const Color divider = Color(0xFFBDBDBD);
  static const Color disabled = Color(0xFFE0E0E0);

  // Gender colors for patient avatars
  static const Color maleLight = Color(0xFFBBDEFB);
  static const Color male = Color(0xFF64B5F6);
  static const Color femaleLight = Color(0xFFF8BBD9);
  static const Color female = Color(0xFFF06292);
}
