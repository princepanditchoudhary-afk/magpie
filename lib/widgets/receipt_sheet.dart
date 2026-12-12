import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../core/app_text.dart';
import '../models/transaction_models.dart';
import '../models/wallet_models.dart';

Future<void> showReceipt(BuildContext context, Txn t, String message) {
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'receipt',
    barrierColor: const Color(0x66000000),
    transitionDuration: const Duration(milliseconds: 420),
    pageBuilder: (_, __, ___) => _Receipt(t: t, message: message),
    transitionBuilder: (_, anim, __, child) {
      final c = CurvedAnimation(
        parent: anim,
        curve: const Cubic(0.32, 0.72, 0.0, 1.0),
        reverseCurve: Curves.easeInCubic,
      );
      return FadeTransition(
        opacity: anim,
        child: SlideTransition(
          position: Tween<Offset>(begin: const Offset(0, 0.12), end: Offset.zero)
              .animate(c),
          child: child,
        ),
      );
    },
  );
}

class _Receipt extends StatelessWidget {
  final Txn t;
  final String message;
  const _Receipt({required this.t, required this.message});

  bool get _pending => t.type == ExpenseType.pendingRequest;
  bool get _income => t.type == ExpenseType.income;

  String get _refId {
    final d = t.id.replaceAll(RegExp(r'[^0-9]'), '');
    final tail = d.length > 12 ? d.substring(d.length - 12) : d;
    return 'VX$tail';
  }

  Widget _dash() => Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: LayoutBuilder(builder: (_, c) {
          final n = (c.maxWidth / 8).floor();
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(
              n,
              (_) => Container(width: 4, height: 1.2, color: AppColors.divider),
            ),
          );
        }),
      );

  Widget _row(String k, String v) => Padding(
        padding: const EdgeInsets.only(bottom: 11),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(k, style: AppText.caption()),
            const SizedBox(width: 16),
            Expanded(
              child: Text(v,
                  textAlign: TextAlign.right,
                  style: AppText.bodyMedium().copyWith(fontSize: 14)),
            ),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    final sign = _pending ? '' : (_income ? '+' : '-');
    final status = _pending ? 'Pending' : 'Successful';
    final color = _pending ? AppColors.textSecondary : AppColors.incomeGreen;
    return Center(
      child: Material(
        type: MaterialType.transparency,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 22),
          padding: const EdgeInsets.fromLTRB(22, 26, 22, 20),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(28),
            boxShadow: const [
              BoxShadow(
                  color: Color(0x33000000),
                  blurRadius: 40,
                  offset: Offset(0, 16)),
            ],
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0, end: 1),
                  duration: const Duration(milliseconds: 700),
                  curve: Curves.easeOutBack,
                  builder: (_, v, child) => Transform.scale(
                      scale: v.clamp(0.0, 1.2).toDouble(), child: child),
                  child: Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                    child: Icon(
                        _pending ? Icons.schedule_rounded : Icons.check_rounded,
                        color: Colors.white,
                        size: 36),
                  ),
                ),
                const SizedBox(height: 14),
                Text(status, style: AppText.titleSmall(color: color)),
                const SizedBox(height: 6),
                Text('$sign${formatMoney(t.amount, t.currency)}',
                    style: AppText.titleMedium().copyWith(fontSize: 32)),
                const SizedBox(height: 4),
                Text(message,
                    textAlign: TextAlign.center, style: AppText.caption()),
                _dash(),
                _row('Type', _pending ? 'Request' : (_income ? 'Received' : 'Sent')),
                _row(_income ? 'From' : 'To', t.title),
                if (t.note.isNotEmpty) _row('Details', t.note),
                _row('Card', t.cardLabel),
                _row('Date and time', t.subtitle),
                _row('Reference', _refId),
                _dash(),
                GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    height: 50,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: const Color(0xFF111111),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text('Done',
                        style: AppText.bodyMedium(color: Colors.white)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
