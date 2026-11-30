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
      (icon: Icons.send_rounded, label: 'Send', onTap: onSend),
      (icon: Icons.download_rounded, label: 'Request', onTap: onRequest),
      (icon: Icons.arrow_upward_rounded, label: 'TopUp', onTap: onTopUp),
      (icon: Icons.more_horiz_rounded, label: 'More', onTap: onMore),
    ];

    return Row(
      children: actions.map((item) {
        return Expanded(
          child: PressScale(
            onTap: item.onTap,
            haptic: hapticsEnabled,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 58,
                  height: 58,
                  decoration: const BoxDecoration(
                    color: AppColors.surface,
                    shape: BoxShape.circle,
                    boxShadow: AppColors.softShadow,
                  ),
                  child: Icon(item.icon, color: AppColors.purple, size: 25),
                ),
                const SizedBox(height: 8),
                Text(
                  item.label,
                  style: AppText.caption(color: AppColors.textSecondary),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}
