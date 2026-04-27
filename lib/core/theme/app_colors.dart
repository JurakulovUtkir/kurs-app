import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const Color primary = Color(0xFF6366F1);
  static const Color primaryDark = Color(0xFF4F46E5);
  static const Color secondary = Color(0xFF06B6D4);
  static const Color accent = Color(0xFFF59E0B);

  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color danger = Color(0xFFEF4444);
  static const Color info = Color(0xFF3B82F6);

  static const Color lightBg = Color(0xFFF8FAFC);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightBorder = Color(0xFFE2E8F0);
  static const Color lightTextPrimary = Color(0xFF0F172A);
  static const Color lightTextSecondary = Color(0xFF64748B);

  static const Color darkBg = Color(0xFF0B1020);
  static const Color darkSurface = Color(0xFF111827);
  static const Color darkCard = Color(0xFF1E293B);
  static const Color darkBorder = Color(0xFF334155);
  static const Color darkTextPrimary = Color(0xFFF1F5F9);
  static const Color darkTextSecondary = Color(0xFF94A3B8);

  static const List<Color> chartPalette = [
    Color(0xFF6366F1),
    Color(0xFF06B6D4),
    Color(0xFFF59E0B),
    Color(0xFF10B981),
    Color(0xFFEF4444),
    Color(0xFF8B5CF6),
    Color(0xFFEC4899),
    Color(0xFF14B8A6),
  ];

  static Color toneColor(String tone) {
    switch (tone) {
      case 'good':
        return success;
      case 'bad':
        return danger;
      case 'warn':
        return warning;
      default:
        return info;
    }
  }

  static Color roleColor(String role) {
    switch (role) {
      case 'super_admin':
        return const Color(0xFFEC4899);
      case 'admin':
        return primary;
      case 'teacher':
        return secondary;
      case 'super_support_teacher':
        return const Color(0xFF8B5CF6);
      case 'support_teacher':
        return info;
      case 'student':
        return success;
      default:
        return const Color(0xFF94A3B8);
    }
  }
}
