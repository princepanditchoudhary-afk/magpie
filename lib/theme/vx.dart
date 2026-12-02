import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';

class VX {
  static const ink = Color(0xFF111111);
  static const bg = Color(0xFFF2F2F7);
  static const card = Color(0xFFFFFFFF);
  static const blue = Color(0xFF0A60D6);
  static const green = Color(0xFF34C759);
  static const muted = Color(0xFF6C6C70);
  static const sep = Color(0xFFE5E5EA);
  static const radius = 24.0;

  static const softShadow = [
    BoxShadow(color: Color(0x0D000000), blurRadius: 4, offset: Offset(0, 1)),
  ];
  static const deepShadow = [
    BoxShadow(color: Color(0x47000000), blurRadius: 36, offset: Offset(0, 18)),
  ];

  static const font = TextStyle(
    fontFamily: '.SF Pro Text',
    fontFamilyFallback: ['Inter', 'Roboto'],
    color: ink,
  );
  static final large = font.copyWith(
      fontSize: 34, fontWeight: FontWeight.w700, letterSpacing: -0.6);
  static final h2 = font.copyWith(fontSize: 20, fontWeight: FontWeight.w700);
  static final body = font.copyWith(fontSize: 16);
  static final bold = font.copyWith(fontSize: 16, fontWeight: FontWeight.w600);
  static final small = font.copyWith(fontSize: 13, color: muted);

  static CupertinoThemeData theme() => CupertinoThemeData(
        primaryColor: blue,
        scaffoldBackgroundColor: bg,
        textTheme: CupertinoTextThemeData(textStyle: body),
      );

  static void tap() => HapticFeedback.lightImpact();
}
