import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppText {
  AppText._();

  static TextStyle display({Color color = AppColors.textPrimary}) =>
      GoogleFonts.inter(fontSize: 32, fontWeight: FontWeight.w700, letterSpacing: -1.0, color: color);

  static TextStyle titleLarge({Color color = AppColors.textPrimary}) =>
      GoogleFonts.inter(fontSize: 24, fontWeight: FontWeight.w700, letterSpacing: -0.6, color: color);

  static TextStyle titleMedium({Color color = AppColors.textPrimary}) =>
      GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w700, letterSpacing: -0.4, color: color);

  static TextStyle titleSmall({Color color = AppColors.textPrimary}) =>
      GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600, letterSpacing: -0.3, color: color);

  static TextStyle body({Color color = AppColors.textPrimary}) =>
      GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w400, letterSpacing: -0.1, color: color);

  static TextStyle bodyMedium({Color color = AppColors.textPrimary}) =>
      GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w500, letterSpacing: -0.1, color: color);

  static TextStyle caption({Color color = AppColors.textSecondary}) =>
      GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w400, color: color);

  static TextStyle cardBalance({Color color = Colors.white}) =>
      GoogleFonts.inter(fontSize: 30, fontWeight: FontWeight.w800, letterSpacing: -0.8, color: color);

  static TextStyle cardLabel({Color color = Colors.white}) =>
      GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w600, letterSpacing: 1.2, color: color);

  static TextStyle cardValue({Color color = Colors.white}) =>
      GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, letterSpacing: 0.4, color: color);

  static TextStyle button({Color color = Colors.white}) =>
      GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w600, letterSpacing: -0.1, color: color);
}
