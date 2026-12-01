import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../core/app_text.dart';
import 'press_scale.dart';

class QuickActions extends StatelessWidget {
  final VoidCallback onSend;
  final VoidCallback onRequest;
  final VoidCallback onTopUp;
  final VoidCallback onMore;
  final bool hapticsEnabled;

  const QuickActions({
    super.key,
    required this.onSend,
    required this.onRequest,
    required this.onTopUp,
    required this.onMore,
    this.hapticsEnabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final actions = [
      (icon: Icons.north_east_rounded, label: 'Send', onTap: onSend),
      (icon: Icons.south_west_rounded, label: 'Request', onTap: onRequest),
      (icon: Icons.credit_card_rounded, label: 'TopUp', onTap: onTopUp),
      (icon: Icons.apps_rounded, label: 'More', onTap: onMore),
    ];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(26),
        boxShadow: AppColors.softShadow,
      ),
      child: Row(
        children: actions.map((item) {
          return Expanded(
            child: PressScale(
              onTap: item.onTap,
              haptic: hapticsEnabled,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 54,
                    height: 54,
                    decoration: const BoxDecoration(
                      color: Color(0xFFF2F2F7),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(item.icon,
                        color: AppColors.textPrimary, size: 24),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    item.label,
                    style: AppText.caption(color: AppColors.textPrimary)
                        .copyWith(fontWeight: FontWeight.w500),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
