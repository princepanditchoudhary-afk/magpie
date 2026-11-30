import 'package:flutter/material.dart';

class _Brand {
  final String label;
  final Color bg;
  final Color fg;
  final IconData? icon;
  final String? letter;
  const _Brand(
    this.label,
    this.bg, {
    this.fg = Colors.white,
    this.icon,
    this.letter,
  });
}

const Map<String, _Brand> _brands = {
  'youtube': _Brand('YouTube', Color(0xFFFF0000), icon: Icons.play_arrow_rounded),
  'netflix': _Brand('Netflix', Color(0xFF141414), fg: Color(0xFFE50914), letter: 'N'),
  'spotify': _Brand('Spotify', Color(0xFF1DB954), icon: Icons.graphic_eq_rounded),
  'prime': _Brand('Prime Video', Color(0xFF00A8E1), icon: Icons.play_circle_fill_rounded),
  'disney': _Brand('Disney+', Color(0xFF113CCF), letter: 'D+'),
  'chatgpt': _Brand('ChatGPT', Color(0xFF10A37F), icon: Icons.chat_bubble_rounded),
  'claude': _Brand('Claude', Color(0xFFD97757), letter: 'C'),
  'gemini': _Brand('Gemini', Color(0xFF4285F4), icon: Icons.auto_awesome_rounded),
  'perplexity': _Brand('Perplexity', Color(0xFF20808D), icon: Icons.search_rounded),
  'copilot': _Brand('Copilot', Color(0xFF0078D4), icon: Icons.assistant_rounded),
  'cursor': _Brand('Cursor', Color(0xFF111111), icon: Icons.near_me_rounded),
  'midjourney': _Brand('Midjourney', Color(0xFF1F1F2E), icon: Icons.brush_rounded),
  'notion': _Brand('Notion', Color(0xFFF1F1EF), fg: Color(0xFF111111), letter: 'N'),
  'googleone': _Brand('Google One', Color(0xFF34A853), letter: '1'),
  'icloud': _Brand('iCloud', Color(0xFF3693F5), icon: Icons.cloud_rounded),
  'github': _Brand('GitHub', Color(0xFF24292F), icon: Icons.code_rounded),
};

final List<String> kBrandKeys = _brands.keys.toList();

String brandLabel(String key) => _brands[key]?.label ?? key;

class BrandBadge extends StatelessWidget {
  final String logoKey;
  final double size;

  const BrandBadge({super.key, required this.logoKey, this.size = 44});

  @override
  Widget build(BuildContext context) {
    final b = _brands[logoKey];
    if (b == null) return SizedBox(width: size, height: size);
    final letter = b.letter;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: b.bg,
        borderRadius: BorderRadius.circular(size * 0.32),
      ),
      child: b.icon != null
          ? Icon(b.icon, color: b.fg, size: size * 0.55)
          : Text(
              letter ?? '',
              style: TextStyle(
                color: b.fg,
                fontWeight: FontWeight.w800,
                fontSize: size * ((letter?.length ?? 1) > 1 ? 0.34 : 0.46),
              ),
            ),
    );
  }
}
