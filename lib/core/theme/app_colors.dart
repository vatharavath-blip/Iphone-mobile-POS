import 'package:flutter/material.dart';

class AppColors {
  // Brand Palette (Deep Green & Gold)
  static const Color brandGreen = Color(0xFF0E3B2E); // Deep Green
  static const Color accentGold = Color(0xFFD4A94A); // Ornate Gold
  static const Color primaryAmber = Color(0xFFD4A94A); // Alias for compatibility

  // Layered Dark Surfaces
  static const Color bgPage = Color(0xFF0E0E10); // Darkest background
  static const Color bgSurface = Color(0xFF1A1A1D); // Cards, nav bar, header
  static const Color bgSurfaceRaised = Color(0xFF242428); // Dialogs & popovers

  // Backward compatibility aliases
  static const Color background = Color(0xFF0E0E10);
  static const Color darkBg = Color(0xFF0E0E10);
  static const Color cardBackground = Color(0xFF1A1A1D);
  static const Color cardBg = Color(0xFF1A1A1D);
  static const Color cardElevated = Color(0xFF242428);
  static const Color cardBgElevated = Color(0xFF242428);
  static const Color cardBorder = Color(0xFF2A2A2E);
  static const Color borderSubtle = Color(0xFF2A2A2E);

  // Status Colors (3px Left Bar & Soft Pill Badges)
  static const Color statusAvailable = Color(0xFF10B981); // Available Green
  static const Color statusOccupied = Color(0xFFF43F5E); // Occupied Coral/Red
  static const Color accentGreen = Color(0xFF10B981);
  static const Color accentRed = Color(0xFFF43F5E);
  static const Color accentBlue = Color(0xFF3B82F6);

  // Typography & Inputs
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFF9CA3AF);
  static const Color textMuted = Color(0xFF6B7280);
  static const Color inputBackground = Color(0xFF141416);
  static const Color inputBg = Color(0xFF141416);

  // Light Theme Fallback
  static const Color lightBackground = Color(0xFFF8FAFC);
  static const Color lightCardBackground = Color(0xFFFFFFFF);
  static const Color lightTextPrimary = Color(0xFF0F172A);
  static const Color lightTextSecondary = Color(0xFF475569);
}
