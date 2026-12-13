import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:gal/gal.dart';
import '../core/app_colors.dart';
import '../core/app_text.dart';
import '../core/secure_flag.dart';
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

class _Receipt extends StatefulWidget {
  final Txn t;
  final String message;
  const _Receipt({required this.t, required this.message});
  @override
  State<_Receipt> createState() => _ReceiptState();
}

class _ReceiptState extends State<_Receipt> {
  final GlobalKey _shot = GlobalKey();
  bool _busy = false;
  String? _status;

  @override
  void initState() {
    super.initState();
    SecureFlag.set(false);
  }

  @override
  void dispose() {
    SecureFlag.set(true);
    super.dispose();
  }

  Txn get t => widget.t;
  bool get _pending => t.type == ExpenseType.pendingRequest;
  bool get _income => t.type == ExpenseType.income;

  String get _refId {
    final d = t.id.replaceAll(RegExp(r'[^0-9]'), '');
    final tail = d.length > 12 ? d.substring(d.length - 12) : d;
    return 'VX$tail';
  }

  Future<void> _save() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _status = null;
    });
    try {
      final ro = _shot.currentContext?.findRenderObject();
      if (ro is! RenderRepaintBoundary) throw StateError('no boundary');
      final img = await ro.toImage(pixelRatio: 3.0);
      final bd = await img.toByteData(format: ui.ImageByteFormat.png);
      if (bd == null) throw StateError('no bytes');
      if (!await Gal.hasAccess()) {
        await Gal.requestAccess();
      }
      await Gal.putImageBytes(bd.buffer.asUint8List());
      if (mounted) setState(() => _status = 'Saved to your gallery');
    } catch (_) {
      if (mounted) setState(() => _status = 'Could not save the image');
    }
    if (mounted) setState(() => _busy = false);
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

  Widget _btn(String label, bool dark, VoidCallback? onTap) =>
      GestureDetector(
        onTap: onTap,
        child: Container(
          height: 50,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: dark ? const Color(0xFF111111) : AppColors.surface,
            border: dark ? null : Border.all(color: AppColors.divider),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(label,
              style: AppText.bodyMedium(
                  color: dark ? Colors.white : AppColors.textPrimary)),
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
          child: ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  RepaintBoundary(
                    key: _shot,
                    child: Container(
                      color: AppColors.surface,
                      padding: const EdgeInsets.fromLTRB(22, 26, 22, 6),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          TweenAnimationBuilder<double>(
                            tween: Tween<double>(begin: 0, end: 1),
                            duration: const Duration(milliseconds: 700),
                            curve: Curves.easeOutBack,
                            builder: (_, v, child) => Transform.scale(
                                scale: v.clamp(0.0, 1.2).toDouble(),
                                child: child),
                            child: Container(
                              width: 64,
                              height: 64,
                              decoration: BoxDecoration(
                                  color: color, shape: BoxShape.circle),
                              child: Icon(
                                  _pending
                                      ? Icons.schedule_rounded
                                      : Icons.check_rounded,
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
                          Text(widget.message,
                              textAlign: TextAlign.center,
                              style: AppText.caption()),
                          _dash(),
                          _row('Type',
                              _pending ? 'Request' : (_income ? 'Received' : 'Sent')),
                          _row('Transaction', t.title),
                          if (t.note.isNotEmpty) _row('Details', t.note),
                          _row('Card', t.cardLabel),
                          _row('Date and time', t.subtitle),
                          _row('Reference', _refId),
                          const SizedBox(height: 4),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(22, 4, 22, 20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (_status != null)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Text(_status!, style: AppText.caption()),
                          ),
                        Row(children: [
                          Expanded(
                              child: _btn(_busy ? 'Saving...' : 'Save image',
                                  false, _busy ? null : _save)),
                          const SizedBox(width: 10),
                          Expanded(
                              child: _btn('Done', true,
                                  () => Navigator.of(context).pop())),
                        ]),
                      ],
                    ),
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
