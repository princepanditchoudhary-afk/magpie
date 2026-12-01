import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../core/app_text.dart';
import 'press_scale.dart';

class FloatingNavBar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onSelect;

  const FloatingNavBar({
    super.key,
    required this.selectedIndex,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final items = <({IconData icon, String label})>[
      (icon: CupertinoIcons.house_fill, label: 'Home'),
      (icon: CupertinoIcons.doc_text_fill, label: 'Activity'),
      (icon: CupertinoIcons.chart_bar_alt_fill, label: 'Stats'),
      (icon: CupertinoIcons.person_fill, label: 'Profile'),
    ];

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0xFF1C1C1E),
        borderRadius: BorderRadius.circular(34),
        boxShadow: const [
          BoxShadow(
            color: Color(0x40000000),
            blurRadius: 24,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(items.length, (i) {
          final selected = i == selectedIndex;
          final item = items[i];
          return PressScale(
            onTap: () => onSelect(i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              margin: const EdgeInsets.symmetric(horizontal: 2),
              padding: EdgeInsets.symmetric(
                horizontal: selected ? 18 : 14,
                vertical: 12,
              ),
              decoration: BoxDecoration(
                color: selected ? Colors.white : Colors.transparent,
                borderRadius: BorderRadius.circular(26),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    item.icon,
                    size: 22,
                    color: selected ? Colors.black : const Color(0xFFB0B0B8),
                  ),
                  if (selected) ...[
                    const SizedBox(width: 8),
                    Text(
                      item.label,
                      style: AppText.bodyMedium(color: Colors.black)
                          .copyWith(fontWeight: FontWeight.w600),
                    ),
                  ],
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}
