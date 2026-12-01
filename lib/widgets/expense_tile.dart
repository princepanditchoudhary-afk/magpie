import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/app_colors.dart';
import '../core/app_text.dart';
import 'brand_badge.dart';
import '../models/wallet_models.dart';

class ExpenseTile extends StatelessWidget {
  final ExpenseItem expense;
  final VoidCallback onDismissed;
  final VoidCallback? onTap;
  final int index;
  final bool hapticsEnabled;

  const ExpenseTile({
    super.key,
    required this.expense,
    required this.onDismissed,
    this.onTap,
    this.index = 0,
    this.hapticsEnabled = true,
  });

  static ({IconData icon, Color fg, Color bg}) _visualsFor(
    String iconKey,
    ExpenseType type,
  ) {
    switch (iconKey) {
      case 'grocery':
        return (
          icon: Icons.shopping_cart_outlined,
          fg: AppColors.purple,
          bg: AppColors.purpleSoft,
        );
      case 'food':
        return (
          icon: Icons.restaurant_outlined,
          fg: AppColors.amber,
          bg: AppColors.pendingAmberSoft,
        );
      case 'taxi':
        return (
          icon: Icons.local_taxi_outlined,
          fg: AppColors.teal,
          bg: const Color(0xFFE5F5F3),
        );
      case 'media':
        return (
          icon: Icons.movie_filter_outlined,
          fg: AppColors.badgeRed,
          bg: AppColors.badgeRedSoft,
        );
      case 'send':
        return (
          icon: Icons.arrow_outward_rounded,
          fg: AppColors.badgeRed,
          bg: AppColors.badgeRedSoft,
        );
      case 'request':
        return (
          icon: Icons.schedule_outlined,
          fg: AppColors.pendingAmber,
          bg: AppColors.pendingAmberSoft,
        );
      case 'topup':
      case 'income':
        return (
          icon: Icons.arrow_downward_rounded,
          fg: AppColors.incomeGreen,
          bg: AppColors.incomeGreenSoft,
        );
      default:
        return (
          icon: type == ExpenseType.income
              ? Icons.arrow_downward_rounded
              : Icons.receipt_long_outlined,
          fg: AppColors.purple,
          bg: AppColors.purpleSoft,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final vis = _visualsFor(expense.iconKey, expense.type);

    final String amountText;
    final Color amountColor;
    switch (expense.type) {
      case ExpenseType.income:
        amountText = '+ ${formatCurrency(expense.amount)}';
        amountColor = AppColors.incomeGreen;
        break;
      case ExpenseType.pendingRequest:
        amountText = formatCurrency(expense.amount);
        amountColor = AppColors.pendingAmber;
        break;
      case ExpenseType.expense:
        amountText = '- ${formatCurrency(expense.amount)}';
        amountColor = AppColors.badgeRed;
        break;
    }

    final double startDelay = (index * 0.08).clamp(0.0, 0.4);

    return TweenAnimationBuilder<double>(
      key: ValueKey('anim_${expense.id}'),
      tween: Tween<double>(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 350 + (index * 55).clamp(0, 300)),
      curve: Interval(startDelay, 1.0, curve: Curves.easeOutQuint),
      builder: (context, t, child) {
        return Opacity(
          opacity: t.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, (1 - t) * 14),
            child: child,
          ),
        );
      },
      child: Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Dismissible(
          key: ValueKey(expense.id),
          direction: DismissDirection.endToStart,
          onDismissed: (_) {
            if (hapticsEnabled) HapticFeedback.mediumImpact();
            onDismissed();
          },
          background: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            decoration: BoxDecoration(
              color: AppColors.badgeRed,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Icon(
              Icons.delete_outline_rounded,
              color: Colors.white,
              size: 24,
            ),
          ),
          child: GestureDetector(
            onTap: onTap,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0x0F000000), width: 0.5),
                boxShadow: AppColors.softShadow,
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF2F2F7),
                      shape: BoxShape.circle,
                    ),
                    child: expense.logoKey != null
                        ? BrandBadge(logoKey: expense.logoKey!, size: 44)
                        : Icon(vis.icon, color: AppColors.textPrimary, size: 21),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          expense.title,
                          style: AppText.bodyMedium(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          expense.subtitle,
                          style: AppText.caption().copyWith(fontSize: 12),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        amountText,
                        style: AppText.bodyMedium(color: amountColor)
                            .copyWith(fontWeight: FontWeight.w600),
                      ),
                      if (expense.type == ExpenseType.pendingRequest) ...[
                        const SizedBox(height: 2),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.pendingAmberSoft,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'Pending',
                            style: AppText.caption(color: AppColors.pendingAmber)
                                .copyWith(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
