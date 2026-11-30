import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../core/app_text.dart';

class ExpenseCategory {
  final IconData icon;
  final Color color;
  final Color bgColor;
  final String title;
  final String subtitle;
  final String amount;
  final bool isDebit;

  const ExpenseCategory({
    required this.icon,
    required this.color,
    required this.bgColor,
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.isDebit,
  });
}

class ExpenseTile extends StatelessWidget {
  final ExpenseCategory expense;

  const ExpenseTile({super.key, required this.expense});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        boxShadow: AppColors.softShadow,
      ),
      child: Row(
        children: [
          // Icon Container
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: expense.bgColor,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(expense.icon, color: expense.color, size: 22),
          ),
          const SizedBox(width: 14),
          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(expense.title, style: AppText.bodyMedium()),
                const SizedBox(height: 2),
                Text(expense.subtitle, style: AppText.caption()),
              ],
            ),
          ),
          // Amount
          Text(
            expense.isDebit ? '- ${expense.amount}' : '+ ${expense.amount}',
            style: AppText.bodyMedium(
              color: expense.isDebit ? AppColors.textPrimary : AppColors.incomeGreen,
            ),
          ),
        ],
      ),
    );
  }
}
