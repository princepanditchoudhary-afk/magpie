import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const Color background = Color(0xFFF2F2F7);
  static const Color surface = Color(0xFFFFFFFF);

  // Brand
  static const Color purple = Color(0xFF0A60D6);
  static const Color purpleDark = Color(0xFF0743A0);
  static const Color purpleSoft = Color(0xFFE5F0FF);
  static const Color teal = Color(0xFF1F7A6B);
  static const Color tealDark = Color(0xFF0F4E44);
  static const Color amber = Color(0xFFC77A1F);
  static const Color amberDark = Color(0xFF8F5412);
  static const Color buttonBlack = Color(0xFF111111);

  // Text
  static const Color textPrimary = Color(0xFF1C1C1E);
  static const Color textSecondary = Color(0xFF8E8E93);
  static const Color textMuted = Color(0xFFAEB0B8);

  // UI
  static const Color divider = Color(0xFFE5E5EA);
  static const Color badgeRed = Color(0xFFFF3B30);
  static const Color badgeRedSoft = Color(0xFFFFECEB);
  static const Color incomeGreen = Color(0xFF34C759);
  static const Color incomeGreenSoft = Color(0xFFE8F9ED);
  static const Color pendingAmber = Color(0xFFFF9500);
  static const Color pendingAmberSoft = Color(0xFFFFF4E5);

  // Card color presets
  static const List<List<Color>> cardPalettes = [
    [Color(0xFF5B3FD9), Color(0xFF3B25A0)], // Purple
    [Color(0xFF1F7A6B), Color(0xFF0F4E44)], // Teal
    [Color(0xFFC77A1F), Color(0xFF8F5412)], // Amber
    [Color(0xFF1E293B), Color(0xFF0F172A)], // Obsidian
    [Color(0xFF2D2D7E), Color(0xFF1A1A5C)], // Indigo
    [Color(0xFF9F1239), Color(0xFF6B0B24)], // Crimson
  ];

  // Shadows
  static const List<BoxShadow> softShadow = [
    BoxShadow(color: Color(0x0A000000), blurRadius: 26, offset: Offset(0, 10)),
    BoxShadow(color: Color(0x08000000), blurRadius: 2, offset: Offset(0, 1)),
  ];
  static const List<BoxShadow> cardShadow = [
    BoxShadow(
      color: Color(0x28000000),
      blurRadius: 28,
      spreadRadius: -2,
      offset: Offset(0, 14),
    ),
  ];
  static const List<BoxShadow> backCardShadow = [
    BoxShadow(
      color: Color(0x14000000),
      blurRadius: 14,
      spreadRadius: -2,
      offset: Offset(0, 6),
    ),
  ];
  static const List<BoxShadow> purpleShadow = [
    BoxShadow(color: Color(0x400A60D6), blurRadius: 18, offset: Offset(0, 7)),
  ];
}
