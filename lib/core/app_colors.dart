import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const Color background = Color(0xFFF2F2F7);
  static const Color surface = Color(0xFFFFFFFF);

  // Brand
  static const Color purple = Color(0xFF5B3FD9);
  static const Color purpleDark = Color(0xFF4A32B3);
  static const Color purpleSoft = Color(0xFFEFEBFF);
  static const Color teal = Color(0xFF1F7A6B);
  static const Color tealDark = Color(0xFF155D51);
  static const Color amber = Color(0xFFC77A1F);
  static const Color amberDark = Color(0xFFA16318);
  static const Color buttonBlack = Color(0xFF111111);

  // Text
  static const Color textPrimary = Color(0xFF1C1C1E);
  static const Color textSecondary = Color(0xFF8E8E93);
  static const Color textMuted = Color(0xFFAEB0B8);

  // UI
  static const Color divider = Color(0xFFE5E5EA);
  static const Color badgeRed = Color(0xFFFF3B30);
  static const Color incomeGreen = Color(0xFF34C759);

  // Shadows
  static const List<BoxShadow> softShadow = [
    BoxShadow(color: Color(0x0D000000), blurRadius: 16, offset: Offset(0, 6)),
  ];
  static const List<BoxShadow> cardShadow = [
    BoxShadow(color: Color(0x22000000), blurRadius: 28, spreadRadius: -2, offset: Offset(0, 14)),
  ];
  static const List<BoxShadow> purpleShadow = [
    BoxShadow(color: Color(0x405B3FD9), blurRadius: 18, offset: Offset(0, 7)),
  ];
}
