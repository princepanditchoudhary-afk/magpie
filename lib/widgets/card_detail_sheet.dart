import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/app_colors.dart';
import '../core/app_text.dart';
import '../models/wallet_models.dart';

const String kDefaultCardKey = 'vx_default_card';

Widget _detailRow(String k, String v) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(k, style: AppText.caption(color: AppColors.textSecondary)),
          Text(v, style: AppText.bodyMedium()),
        ],
      ),
    );

Future<void> showCardDetailSheet(
  BuildContext context,
  WalletCard card,
  VoidCallback onMakeDefault,
) async {
  String? def;
  try {
    def = (await SharedPreferences.getInstance()).getString(kDefaultCardKey);
  } catch (_) {}
  if (!context.mounted) return;
  final isDef = def == card.id;
  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (ctx) => Container(
      padding: const EdgeInsets.fromLTRB(22, 12, 22, 20),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 5,
                decoration: BoxDecoration(
                  color: AppColors.divider,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text('Card details',
                style: AppText.titleSmall()
                    .copyWith(fontSize: 22, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            _detailRow('Card', card.brand),
            const Divider(height: 1, color: AppColors.divider),
            _detailRow('Holder', card.holder),
            const Divider(height: 1, color: AppColors.divider),
            _detailRow('Number', '•••• ${card.lastFour}'),
            const Divider(height: 1, color: AppColors.divider),
            _detailRow('Expiry', card.expiry),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: CupertinoButton(
                color: AppColors.purple,
                borderRadius: BorderRadius.circular(14),
                onPressed: isDef
                    ? null
                    : () async {
                        HapticFeedback.mediumImpact();
                        try {
                          final p = await SharedPreferences.getInstance();
                          await p.setString(kDefaultCardKey, card.id);
                        } catch (_) {}
                        if (ctx.mounted) Navigator.of(ctx).pop();
                        onMakeDefault();
                      },
                child: Text(
                  isDef ? 'Default card' : 'Make default',
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
