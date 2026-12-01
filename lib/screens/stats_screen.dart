import 'package:flutter/material.dart';
import '../widgets/fade_route.dart';
import '../core/app_colors.dart';
import '../core/app_text.dart';
import '../models/transaction_models.dart';
import '../models/wallet_models.dart';

class StatsScreen extends StatelessWidget {
  final List<Txn> txns;

  const StatsScreen({super.key, required this.txns});

  static Future<void> open(BuildContext context, {required List<Txn> txns}) {
    return Navigator.of(context).push(
      FadePageRoute<void>(builder: (_) => StatsScreen(txns: txns)),
    );
  }

  Widget _stat(String label, String value, Color color) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppText.caption()),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: AppText.titleSmall(color: color),
              maxLines: 1,
            ),
          ),
        ],
      ),
    );
  }

  Widget _section(String currency) {
    double income = 0;
    double spent = 0;
    int count = 0;
    final byCat = <TxnCategory, double>{};
    for (final t in txns) {
      if (t.currency != currency) continue;
      if (t.type == ExpenseType.pendingRequest) continue;
      count++;
      if (t.type == ExpenseType.income) {
        income += t.amount;
      } else {
        spent += t.amount;
        byCat[t.category] = (byCat[t.category] ?? 0) + t.amount;
      }
    }
    if (count == 0) return const SizedBox.shrink();

    final net = income - spent;
    final netText =
        '${net < 0 ? '-' : ''}${formatMoney(net.abs(), currency)}';
    final cats = byCat.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final top = cats.take(5).toList();
    final maxV = top.isEmpty ? 1.0 : top.first.value;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        boxShadow: AppColors.softShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$currency overview', style: AppText.titleSmall()),
          const SizedBox(height: 16),
          Row(
            children: [
              _stat('Income', formatMoney(income, currency),
                  AppColors.incomeGreen),
              _stat('Spent', formatMoney(spent, currency), AppColors.badgeRed),
              _stat('Net', netText,
                  net < 0 ? AppColors.badgeRed : AppColors.textPrimary),
            ],
          ),
          if (top.isNotEmpty) ...[
            const SizedBox(height: 20),
            Text('Where it went', style: AppText.bodyMedium()),
            const SizedBox(height: 12),
            ...top.map((e) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(categoryLabel(e.key), style: AppText.caption()),
                        Text(formatMoney(e.value, currency),
                            style: AppText.caption(
                                color: AppColors.textPrimary)),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: (e.value / maxV).clamp(0.0, 1.0),
                        minHeight: 8,
                        backgroundColor: AppColors.purpleSoft,
                        color: AppColors.purple,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(22, 16, 22, 32),
          children: [
            Row(
              children: [
                GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      shape: BoxShape.circle,
                      boxShadow: AppColors.softShadow,
                    ),
                    child: const Icon(Icons.arrow_back_ios_new_rounded,
                        size: 18, color: AppColors.textPrimary),
                  ),
                ),
                const SizedBox(width: 14),
                Text('Stats', style: AppText.titleLarge()),
              ],
            ),
            const SizedBox(height: 22),
            _section('USD'),
            _section('INR'),
            Text(
              'Pending requests are not counted.',
              style: AppText.caption(),
            ),
          ],
        ),
      ),
    );
  }
}
