import 'dart:io';
import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../core/app_text.dart';

class UserAvatar extends StatelessWidget {
  final String name;
  final String? photoPath;
  final double size;
  final Color backgroundColor;

  const UserAvatar({
    super.key,
    required this.name,
    this.photoPath,
    this.size = 44,
    this.backgroundColor = AppColors.purple,
  });

  @override
  Widget build(BuildContext context) {
    final trimmed = name.trim();
    final initial = trimmed.isNotEmpty ? trimmed[0].toUpperCase() : '?';
    final hasFile =
        photoPath != null && photoPath!.isNotEmpty && File(photoPath!).existsSync();

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: backgroundColor,
        shape: BoxShape.circle,
        boxShadow: AppColors.softShadow,
      ),
      clipBehavior: Clip.antiAlias,
      child: hasFile
          ? Image.file(
              File(photoPath!),
              fit: BoxFit.cover,
              width: size,
              height: size,
            )
          : Center(
              child: Text(
                initial,
                style: AppText.titleSmall(color: Colors.white).copyWith(
                  fontSize: size * 0.41,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
    );
  }
}

class CardBrandBadge extends StatelessWidget {
  final String brand;
  final bool darkStyle;

  const CardBrandBadge({
    super.key,
    required this.brand,
    this.darkStyle = false,
  });

  @override
  Widget build(BuildContext context) {
    final upper = brand.toUpperCase();
    if (upper == 'MASTERCARD') {
      return SizedBox(
        width: 40,
        height: 24,
        child: Stack(
          children: [
            Positioned(
              left: 0,
              top: 2,
              child: Container(
                width: 20,
                height: 20,
                decoration: const BoxDecoration(
                  color: Color(0xFFEB001B),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Positioned(
              right: 0,
              top: 2,
              child: Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: const Color(0xFFF79E1B).withValues(alpha: 0.9),
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (upper == 'CARD' || upper == 'UNKNOWN') {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(6),
          color: darkStyle
              ? AppColors.purpleSoft
              : Colors.white.withValues(alpha: 0.18),
        ),
        child: Icon(
          Icons.credit_card_rounded,
          size: 16,
          color: darkStyle ? AppColors.purple : Colors.white,
        ),
      );
    }

    final Color fgColor;
    final Color bgColor;
    switch (upper) {
      case 'AMEX':
        fgColor = darkStyle ? const Color(0xFF006FCF) : Colors.white;
        bgColor = darkStyle
            ? const Color(0xFFE5F2FF)
            : Colors.white.withValues(alpha: 0.2);
        break;
      case 'RUPAY':
        fgColor = darkStyle ? const Color(0xFF0F766E) : Colors.white;
        bgColor = darkStyle
            ? const Color(0xFFE6F7F5)
            : Colors.white.withValues(alpha: 0.2);
        break;
      case 'DISCOVER':
        fgColor = darkStyle ? const Color(0xFFC2410C) : Colors.white;
        bgColor = darkStyle
            ? const Color(0xFFFFEDE5)
            : Colors.white.withValues(alpha: 0.2);
        break;
      default: // VISA
        fgColor = darkStyle ? AppColors.purple : Colors.white;
        bgColor = darkStyle
            ? AppColors.purpleSoft
            : Colors.white.withValues(alpha: 0.18);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(6),
        color: bgColor,
      ),
      child: Text(
        upper,
        style: AppText.caption(color: fgColor).copyWith(
          fontStyle: upper == 'VISA' ? FontStyle.italic : FontStyle.normal,
          fontWeight: FontWeight.w900,
          letterSpacing: upper == 'VISA' ? 1.4 : 0.8,
          fontSize: 12,
        ),
      ),
    );
  }
}
