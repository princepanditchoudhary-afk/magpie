import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/app_text.dart';
import '../core/app_extras.dart';
import '../models/transaction_models.dart';
import '../models/wallet_models.dart';

class VxNotif {
  final IconData icon;
  final String kind, title, body;
  final DateTime at;
  VxNotif(this.icon, this.kind, this.title, this.body) : at = DateTime.now();
}

class VxNotifs {
  static final items = ValueNotifier<List<VxNotif>>([]);
  static OverlayState? _overlay;
  static Timer? _timer;
  static void Function(Txn)? onTxn;
  static int _i = 0;

  static final _pool = <List<Object>>[
    [Icons.south_west_rounded, 'Payments', 'Payment received', '\$3,200.00 from Salary just landed in your card.'],
    [Icons.autorenew_rounded, 'SIP', 'SIP debited', 'Your monthly \$200 SIP into Index Fund was processed.'],
    [Icons.currency_bitcoin, 'Crypto', 'BTC is up 3.2% today', 'Your crypto holding is now worth \$1,240.'],
    [Icons.lightbulb_outline_rounded, 'Tips', 'Pay yourself first', 'Move 20% of your salary to savings before you spend.'],
    [Icons.south_west_rounded, 'Payments', 'Refund received', '\$48.00 refund was added to your card.'],
    [Icons.currency_bitcoin, 'Crypto', 'ETH dipped 2.1%', 'A small dip. Long-term holders usually stay calm.'],
    [Icons.autorenew_rounded, 'SIP', 'SIP reminder', 'Your next SIP is due in 2 days. Keep balance ready.'],
    [Icons.lightbulb_outline_rounded, 'Tips', 'Track small spends', 'Coffee and snacks add up. Check this week in Activity.'],
  ];

  static VxNotif _next() {
    final p = _pool[_i++ % _pool.length];
    return VxNotif(p[0] as IconData, p[1] as String, p[2] as String, p[3] as String);
  }

  static void start(BuildContext context) {
    if (_timer != null) return;
    _overlay = Overlay.of(context, rootOverlay: true);
    if (items.value.isEmpty) {
      items.value = [_next(), _next()];
    }
    AppExtras.load();
    _schedule(30);
  }

  static const List<int> _gaps = [150, 210, 180, 240, 195];
  static int _g = 0;

  static void _schedule(int secs) {
    _timer = Timer(Duration(seconds: secs), () {
      _fire();
      _schedule(_gaps[_g++ % _gaps.length]);
    });
  }

  static void _fire() {
    if (!AppExtras.alerts) return;
    final n = _next();
    items.value = [n, ...items.value].take(50).toList();
    _show(n);
    try {
      final cb = onTxn;
      if (cb != null) {
        double amt = 0;
        bool inc = true;
        if (n.title == 'Payment received') {
          amt = 3200;
        } else if (n.title == 'Refund received') {
          amt = 48;
        } else if (n.title == 'SIP debited') {
          amt = 200;
          inc = false;
        }
        if (amt > 0) {
          cb(Txn(
            id: 'txn_alert_${DateTime.now().microsecondsSinceEpoch}',
            iconKey: inc ? 'income' : 'stock',
            title: n.title,
            subtitle: _stamp(),
            amount: amt,
            type: inc ? ExpenseType.income : ExpenseType.expense,
            category: inc ? TxnCategory.income : TxnCategory.mutualFund,
            cardLabel: 'Auto',
          ));
        }
      }
    } catch (_) {}
  }

  static void _show(VxNotif n) {
    final o = _overlay;
    if (o == null) return;
    try {
      late OverlayEntry e;
      e = OverlayEntry(
        builder: (ctx) => Positioned(
          top: MediaQuery.of(ctx).padding.top + 8,
          left: 12,
          right: 12,
          child: Material(
            color: Colors.transparent,
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: 1),
              duration: const Duration(milliseconds: 600),
              curve: const Cubic(0.32, 0.72, 0.0, 1.0),
              builder: (c, t, child) => Transform.translate(
                offset: Offset(0, (t - 1) * 120),
                child: Opacity(opacity: t.clamp(0.0, 1.0), child: child),
              ),
              child: Dismissible(
                key: ValueKey<int>(n.at.microsecondsSinceEpoch),
                direction: DismissDirection.up,
                onDismissed: (_) {
                  if (e.mounted) e.remove();
                },
                child: NotifCard(n),
              ),
            ),
          ),
        ),
      );
      o.insert(e);
      HapticFeedback.mediumImpact();
      Timer(const Duration(seconds: 5), () {
        if (e.mounted) e.remove();
      });
    } catch (_) {}
  }
}

int _si = 0;

DateTime _pickTime() {
  const offs = [0, 1, 0, 2, 3, 1, 5, 0, 4, 2];
  const hrs = [9, 14, 18, 11, 20, 8, 16, 13, 19, 10];
  const mins = [5, 42, 18, 53, 27, 36, 11, 48, 22, 59];
  final i = _si++ % offs.length;
  final now = DateTime.now();
  if (offs[i] == 0) {
    return now.subtract(Duration(minutes: 10 + (i * 37) % 170));
  }
  final day = now.subtract(Duration(days: offs[i]));
  return DateTime(day.year, day.month, day.day, hrs[i], mins[i]);
}

String _stamp() {
  final d = _pickTime();
  const m = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
  final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
  final mm = d.minute.toString().padLeft(2, '0');
  return '${d.day} ${m[d.month - 1]}, $h:$mm ${d.hour >= 12 ? 'PM' : 'AM'}';
}

String _ago(DateTime t) {
  final d = DateTime.now().difference(t);
  if (d.inMinutes < 1) return 'now';
  if (d.inHours < 1) return '${d.inMinutes}m';
  if (d.inDays < 1) return '${d.inHours}h';
  return '${d.inDays}d';
}

class NotifCard extends StatelessWidget {
  final VxNotif n;
  const NotifCard(this.n, {super.key});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xF2FFFFFF),
          borderRadius: BorderRadius.circular(22),
          boxShadow: const [
            BoxShadow(color: Color(0x1F000000), blurRadius: 18, offset: Offset(0, 6)),
          ],
        ),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFF111111),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(n.icon, color: Colors.white, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text('VORTX \u00b7 ${n.kind}',
                    style: AppText.caption().copyWith(fontSize: 12)),
                Text(_ago(n.at), style: AppText.caption().copyWith(fontSize: 12)),
              ]),
              const SizedBox(height: 2),
              Text(n.title,
                  style: AppText.bodyMedium().copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 2),
              Text(n.body, style: AppText.caption().copyWith(fontSize: 13.5)),
            ]),
          ),
        ]),
      );
}

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});
  static Future<void> open(BuildContext context) => Navigator.of(context)
      .push(CupertinoPageRoute<void>(builder: (_) => const NotificationsScreen()));
  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  String _f = 'All';
  @override
  Widget build(BuildContext context) {
    const kinds = ['All', 'Payments', 'SIP', 'Crypto', 'Tips'];
    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F7),
      body: SafeArea(
        child: ValueListenableBuilder<List<VxNotif>>(
          valueListenable: VxNotifs.items,
          builder: (_, all, __) {
            final list = _f == 'All' ? all : all.where((x) => x.kind == _f).toList();
            return ListView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              children: [
                Row(children: [
                  CupertinoButton(
                    padding: EdgeInsets.zero,
                    minSize: 44,
                    onPressed: () => Navigator.of(context).maybePop(),
                    child: const Icon(CupertinoIcons.back, color: Color(0xFF0A60D6)),
                  ),
                ]),
                Text('Notifications',
                    style: AppText.titleLarge().copyWith(fontSize: 34, letterSpacing: -0.6)),
                const SizedBox(height: 12),
                SizedBox(
                  height: 36,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      for (final k in kinds)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: GestureDetector(
                            onTap: () {
                              HapticFeedback.selectionClick();
                              setState(() => _f = k);
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: _f == k ? const Color(0xFF111111) : Colors.white,
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: Text(k,
                                  style: AppText.caption(
                                          color: _f == k ? Colors.white : const Color(0xFF111111))
                                      .copyWith(fontSize: 14, fontWeight: FontWeight.w500)),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                if (list.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 60),
                    child: Center(child: Text('No alerts yet', style: AppText.caption())),
                  ),
                for (final n in list)
                  Padding(padding: const EdgeInsets.only(bottom: 10), child: NotifCard(n)),
                const SizedBox(height: 8),
                Center(
                  child: Text('Simulated demo alerts, delivered over time',
                      style: AppText.caption().copyWith(fontSize: 12)),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
