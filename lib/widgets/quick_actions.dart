import 'package:flutter/cupertino.dart';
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
      (icon: CupertinoIcons.arrow_up_right, label: 'Send', onTap: onSend),
      (icon: CupertinoIcons.arrow_down_left, label: 'Request', onTap: onRequest),
      (icon: CupertinoIcons.creditcard_fill, label: 'TopUp', onTap: onTopUp),
      (icon: CupertinoIcons.square_grid_2x2_fill, label: 'More', onTap: onMore),
    ];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0x0F000000), width: 0.5),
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
                    width: 52,
                    height: 52,
                    decoration: const BoxDecoration(
                      color: Color(0xFFF2F2F7),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(item.icon,
                        color: AppColors.textPrimary, size: 22),
                  ),
                  const SizedBox(height: 6),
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
