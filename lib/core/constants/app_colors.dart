import 'package:flutter/material.dart';

/// App color palette - Futuristic Neon Theme
class AppColors {
  // Primary backgrounds
  static const Color background = Color(0xFF0A1628);
  static const Color surface = Color(0xFF132238);
  static const Color card = Color(0xFF1A2F4A);
  
  // Neon accents
  static const Color neonCyan = Color(0xFF00D4FF);
  static const Color neonMagenta = Color(0xFFFF00E5);
  static const Color neonLime = Color(0xFF00FF88);
  static const Color neonOrange = Color(0xFFFF8C00);
  
  // Health status colors
  static const Color healthGood = Color(0xFF00FF88);
  static const Color healthWarning = Color(0xFFFFD700);
  static const Color healthDanger = Color(0xFFFF4444);
  static const Color sosRed = Color(0xFFFF0040);
  
  // Text colors
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFF8B9DC3);
  static const Color textMuted = Color(0xFF5C6B8A);
  
  // Glassmorphism
  static const Color glassWhite = Color(0x1AFFFFFF);
  static const Color glassBorder = Color(0x33FFFFFF);
  
  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [neonCyan, neonMagenta],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient healthGradient = LinearGradient(
    colors: [neonLime, neonCyan],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
