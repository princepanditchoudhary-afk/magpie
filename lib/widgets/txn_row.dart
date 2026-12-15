import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/app_colors.dart';
import '../core/app_text.dart';
import '../models/transaction_models.dart';
import '../models/wallet_models.dart';

IconData txnIconFor(String key, TxnCategory cat, ExpenseType type) {
  switch (key) {
    case 'grocery':
      return Icons.shopping_cart_outlined;
    case 'food':
      return Icons.restaurant_outlined;
    case 'taxi':
    case 'transport':
      return Icons.local_taxi_outlined;
    case 'media':
      return Icons.movie_filter_outlined;
    case 'wifi':
      return Icons.wifi_rounded;
    case 'server':
      return Icons.dns_outlined;
    case 'course':
      return Icons.school_outlined;
    case 'sub':
      return Icons.autorenew_rounded;
    case 'fee':
    case 'receipt':
      return Icons.receipt_long_outlined;
    case 'broker':
      return Icons.account_balance_outlined;
    case 'stock':
      return Icons.show_chart_rounded;
    case 'forex':
      return Icons.currency_exchange;
    case 'crypto':
      return Icons.currency_bitcoin;
    case 'usdt':
      return Icons.paid_outlined;
    case 'gold':
      return Icons.workspace_premium_outlined;
    case 'fund':
      return Icons.pie_chart_outline;
    case 'option':
      return Icons.stacked_line_chart;
    case 'dividend':
      return Icons.savings_outlined;
    case 'income':
      return Icons.south_west_rounded;
    case 'send':
      return Icons.north_east_rounded;
    case 'request':
      return Icons.schedule_outlined;
  }
  if (cat == TxnCategory.magpiePay) return Icons.contactless_outlined;
  if (cat == TxnCategory.crypto) return Icons.currency_bitcoin;
  if (cat == TxnCategory.stock || cat == TxnCategory.usStock) {
    return Icons.show_chart_rounded;
  }
  if (cat == TxnCategory.forex) return Icons.currency_exchange;
  if (cat == TxnCategory.fno) return Icons.stacked_line_chart;
  if (cat == TxnCategory.mutualFund) return Icons.pie_chart_outline;
  if (cat == TxnCategory.etf) return Icons.bar_chart_rounded;
  if (cat == TxnCategory.commodity) return Icons.workspace_premium_outlined;
  if (cat == TxnCategory.subscription) return Icons.autorenew_rounded;
  if (type == ExpenseType.income) return Icons.south_west_rounded;
  return Icons.receipt_long_outlined;
}

class GroupedTxnRow extends StatelessWidget {
  final Txn txn;
  final int index;
  final bool isLast;
  final VoidCallback onTap;
  final VoidCallback onDismissed;

  const GroupedTxnRow({
    super.key,
    required this.txn,
    required this.index,
    required this.isLast,
    required this.onTap,
    required this.onDismissed,
  });

  @override
  Widget build(BuildContext context) {
    final isIncome = txn.type == ExpenseType.income;
    final isPending = txn.type == ExpenseType.pendingRequest;
    final money = formatMoney(txn.amount, txn.currency);
    final amountText =
        isPending ? money : (isIncome ? '+ $money' : '\u2212 $money');
    final amountColor = isPending
        ? AppColors.pendingAmber
        : (isIncome ? AppColors.incomeGreen : AppColors.textPrimary);
    final double startDelay = (index * 0.08).clamp(0.0, 0.4).toDouble();

    return TweenAnimationBuilder<double>(
      key: ValueKey<String>('row_${txn.id}'),
      tween: Tween<double>(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 380 + (index * 50).clamp(0, 280)),
      curve: Interval(startDelay, 1.0, curve: Curves.easeOutCubic),
      builder: (context, t, child) => Opacity(
        opacity: t.clamp(0.0, 1.0).toDouble(),
        child: Transform.translate(
          offset: Offset(0, (1 - t) * 12),
          child: child,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Dismissible(
            key: ValueKey<String>(txn.id),
            direction: DismissDirection.endToStart,
            onDismissed: (_) {
              HapticFeedback.mediumImpact();
              onDismissed();
            },
            background: Container(
              color: AppColors.badgeRed,
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.symmetric(horizontal: 22),
              child: const Icon(Icons.delete_outline_rounded,
                  color: Colors.white, size: 24),
            ),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onTap,
              child: Container(
                color: AppColors.surface,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                child: Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: const BoxDecoration(
                        color: Color(0xFFF2F2F7),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        txnIconFor(txn.iconKey, txn.category, txn.type),
                        color: AppColors.textPrimary,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            txn.title,
                            style: AppText.bodyMedium(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            txn.subtitle,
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
                        const SizedBox(height: 2),
                        Text(
                          isPending ? 'Pending' : categoryLabel(txn.category),
                          style: AppText.caption(
                            color: isPending
                                ? AppColors.pendingAmber
                                : AppColors.textMuted,
                          ).copyWith(fontSize: 11),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (!isLast)
            Container(
              margin: const EdgeInsets.only(left: 70),
              height: 0.5,
              color: const Color(0x14000000),
            ),
        ],
      ),
    );
  }
}
