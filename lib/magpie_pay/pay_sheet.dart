import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../core/app_lock.dart';
import '../core/secure_flag.dart';
import '../models/transaction_models.dart';
import '../models/wallet_models.dart';
import '../widgets/app_lock_ui.dart';
import 'pay_store.dart';
import 'upi_parser.dart';

typedef MagpiePaid = void Function(Txn txn, String cardId, double amount);

Future<void> showMagpiePay(
  BuildContext context, {
  required List<WalletCard> cards,
  required MagpiePaid onPaid,
}) async {
  if (cards.isEmpty) return;
  await PayStore.load();
  if (!context.mounted) return;
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _PaySheet(cards: cards, onPaid: onPaid),
  );
}

class _PaySheet extends StatefulWidget {
  final List<WalletCard> cards;
  final MagpiePaid onPaid;
  const _PaySheet({required this.cards, required this.onPaid});
  @override
  State<_PaySheet> createState() => _PaySheetState();
}

class _PaySheetState extends State<_PaySheet> with WidgetsBindingObserver {
  late final MobileScannerController _c;
  late final Widget _cam;
  Timer? _tick;
  int _cardIdx = 0;
  UpiPayee? _payee;
  String _msg = '';
  bool _keypad = false;
  String _digits = '';
  bool _busy = false;
  bool _done = false;
  String _receipt = '';
  String _when = '';
  double _paidAmt = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    SecureFlag.set(true);
    _c = MobileScannerController(
      formats: const [BarcodeFormat.qrCode],
      detectionSpeed: DetectionSpeed.noDuplicates,
      facing: CameraFacing.back,
    );
    _cam = MobileScanner(controller: _c, onDetect: _onDetect);
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (PayStore.autoOn.value) {
        PayStore.autoActive();
        setState(() {});
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      PayStore.stopAuto();
      if (mounted) setState(() {});
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _tick?.cancel();
    PayStore.stopAuto();
    _c.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture cap) {
    if (_busy || _done || _keypad) return;
    for (final b in cap.barcodes) {
      final raw = b.rawValue;
      if (raw == null) continue;
      final p = parseUpi(raw);
      if (p == null) {
        if (mounted) setState(() => _msg = 'Not a payment QR');
        return;
      }
      HapticFeedback.selectionClick();
      if (mounted) {
        setState(() {
          _payee = p;
          _msg = '';
        });
      }
      return;
    }
  }

  String _nowLabel() {
    const m = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    final n = DateTime.now();
    final h = n.hour % 12 == 0 ? 12 : n.hour % 12;
    final mi = n.minute.toString().padLeft(2, '0');
    return '${m[n.month - 1]} ${n.day} \u00b7 $h:$mi ${n.hour >= 12 ? 'PM' : 'AM'}';
  }

  Future<bool> _authenticate(String reason) async {
    if (AppLock.lockSecondsLeft() > 0) {
      if (mounted) setState(() => _msg = AppLock.errorMessage());
      return false;
    }
    if (!AppLock.enabled.value) {
      if (mounted) setState(() => _msg = 'Set an app PIN in Settings first');
      return false;
    }
    if (AppLock.biometricEnabled.value) {
      final ok = await AppLock.authenticateBiometric(reason);
      if (ok) return true;
      if (!mounted) return false;
    }
    return PinVerifyScreen.open(context, title: 'Confirm payment');
  }

  void _onTap() {
    if (_busy || _done) return;
    final p = _payee;
    if (p == null) {
      setState(() => _msg = 'Hold near a QR');
      return;
    }
    double? amt = p.amount;
    if (amt == null && PayStore.autoActive()) amt = PayStore.autoPreset;
    if (amt == null) {
      setState(() {
        _keypad = true;
        _msg = '';
      });
      return;
    }
    _pay(amt);
  }

  Future<void> _pay(double amt) async {
    final p = _payee;
    if (p == null || _busy) return;
    final card = widget.cards[_cardIdx];
    final err = PayStore.checkLimits(amt, card.balance);
    if (err != null) {
      setState(() => _msg = err);
      return;
    }
    setState(() {
      _busy = true;
      _msg = '';
    });
    if (!PayStore.autoActive()) {
      final ok = await _authenticate('Confirm payment');
      if (!mounted) return;
      if (!ok) {
        setState(() {
          _busy = false;
          if (_msg.isEmpty) _msg = 'Payment cancelled';
        });
        return;
      }
    }
    final id = PayStore.newReceiptId();
    final when = _nowLabel();
    await PayStore.addSpent(amt);
    final txn = Txn(
      id: id,
      iconKey: 'receipt',
      title: p.name,
      subtitle: when,
      amount: amt,
      type: ExpenseType.expense,
      category: TxnCategory.magpiePay,
      cardLabel: maskedCard(card.brand, card.lastFour),
      currency: 'INR',
      note: 'Magpie Pay \u00b7 $id',
    );
    widget.onPaid(txn, card.id, amt);
    HapticFeedback.mediumImpact();
    try {
      await _c.stop();
    } catch (_) {}
    if (!mounted) return;
    setState(() {
      _busy = false;
      _done = true;
      _receipt = id;
      _when = when;
      _paidAmt = amt;
    });
  }

  Future<void> _toggleAuto(bool v) async {
    if (v) {
      final ok = await _authenticate('Turn on Auto mode');
      if (!mounted) return;
      if (ok) PayStore.startAuto();
    } else {
      PayStore.stopAuto();
    }
    setState(() {});
  }

  void _key(String k) {
    setState(() {
      if (k == '<') {
        if (_digits.isNotEmpty) {
          _digits = _digits.substring(0, _digits.length - 1);
        }
      } else if (k == '.') {
        if (!_digits.contains('.')) {
          _digits = _digits.isEmpty ? '0.' : '$_digits.';
        }
      } else {
        final dot = _digits.indexOf('.');
        if (dot >= 0 && _digits.length - dot > 2) return;
        if (_digits.length >= 7) return;
        _digits += k;
      }
    });
  }

  void _keypadPay() {
    final a = double.tryParse(_digits);
    if (a == null || a <= 0) {
      setState(() => _msg = 'Enter a valid amount');
      return;
    }
    setState(() => _keypad = false);
    _pay(a);
  }

  Future<void> _limitsDialog() async {
    final per = TextEditingController(text: PayStore.perLimit.toStringAsFixed(0));
    final day = TextEditingController(text: PayStore.dayLimit.toStringAsFixed(0));
    final pre = TextEditingController(text: PayStore.autoPreset.toStringAsFixed(0));
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Limits'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _field(per, 'Per payment'),
            _field(day, 'Per day'),
            _field(pre, 'Auto preset amount'),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('Save')),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final a = double.tryParse(per.text);
    final b = double.tryParse(day.text);
    final c = double.tryParse(pre.text);
    if (a == null || b == null || c == null || a <= 0 || b < a || c <= 0 || c > a) {
      setState(() => _msg = 'Invalid limits');
      return;
    }
    await PayStore.saveLimits(a, b, c);
    if (mounted) setState(() => _msg = 'Limits saved');
  }

  Widget _field(TextEditingController c, String label) {
    return TextField(
      controller: c,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(labelText: label),
    );
  }

  Widget _t(String s,
      {double size = 14, FontWeight w = FontWeight.w500, double op = 1}) {
    return Text(s,
        textAlign: TextAlign.center,
        style: TextStyle(
            color: Colors.white.withOpacity(op), fontSize: size, fontWeight: w));
  }

  @override
  Widget build(BuildContext context) {
    final h = MediaQuery.of(context).size.height * 0.68;
    return SizedBox(
      height: h,
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        child: Stack(
          children: [
            Positioned.fill(child: _cam),
            Positioned.fill(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
                child: Container(color: Colors.black.withOpacity(0.42)),
              ),
            ),
            Positioned.fill(
              child: SafeArea(
                top: false,
                child: _done ? _successView() : _payView(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _payView() {
    final card = widget.cards[_cardIdx];
    final body = Column(
      children: [
        const SizedBox(height: 10),
        Container(
          width: 38,
          height: 4,
          decoration: BoxDecoration(
              color: Colors.white38, borderRadius: BorderRadius.circular(2)),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 8, 0),
          child: Row(
            children: [
              Expanded(
                  child: Align(
                      alignment: Alignment.centerLeft,
                      child: _t('Magpie Pay', size: 18, w: FontWeight.w700))),
              IconButton(
                onPressed: _limitsDialog,
                icon: const Icon(Icons.tune_rounded, color: Colors.white),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 44,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            itemCount: widget.cards.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (_, i) {
              final c = widget.cards[i];
              final sel = i == _cardIdx;
              return GestureDetector(
                onTap: () => setState(() => _cardIdx = i),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(sel ? 0.22 : 0.08),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                        color: sel ? Colors.white : Colors.white24),
                  ),
                  child: _t('${c.brand} \u2022\u2022${c.lastFour}', size: 13),
                ),
              );
            },
          ),
        ),
        Expanded(child: Center(child: _keypad ? _keypadView() : _centerView())),
        if (_msg.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: _t(_msg, size: 13, op: 0.85),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 12, 12),
          child: Row(
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: _t(
                    PayStore.autoActive()
                        ? 'Auto mode \u00b7 ${PayStore.autoSecondsLeft() ~/ 60}:${(PayStore.autoSecondsLeft() % 60).toString().padLeft(2, '0')}'
                        : 'Auto mode',
                    size: 14,
                  ),
                ),
              ),
              Switch(
                value: PayStore.autoActive(),
                onChanged: _busy ? null : _toggleAuto,
              ),
            ],
          ),
        ),
      ],
    );
    if (_keypad) return body;
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: _onTap,
      child: body,
    );
    // card is referenced above for future use
  }

  Widget _centerView() {
    final p = _payee;
    if (p == null) {
      return _t('Hold near a QR', size: 16, op: 0.7);
    }
    final amtText = p.amount != null
        ? formatMoney(p.amount!, 'INR')
        : (PayStore.autoActive()
            ? formatMoney(PayStore.autoPreset, 'INR')
            : 'Tap to enter amount');
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _t(p.name, size: 22, w: FontWeight.w700),
          const SizedBox(height: 4),
          _t(p.vpa, size: 13, op: 0.7),
          const SizedBox(height: 14),
          _t(amtText, size: 30, w: FontWeight.w700),
          const SizedBox(height: 10),
          _t('Tap to pay', size: 13, op: 0.7),
        ],
      ),
    );
  }

  Widget _keypadView() {
    const rows = [
      ['1', '2', '3'],
      ['4', '5', '6'],
      ['7', '8', '9'],
      ['.', '0', '<'],
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _t(_digits.isEmpty ? '0' : formatMoney(double.tryParse(_digits) ?? 0, 'INR'),
            size: 30, w: FontWeight.w700),
        const SizedBox(height: 8),
        for (final r in rows)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final k in r)
                InkWell(
                  borderRadius: BorderRadius.circular(30),
                  onTap: () => _key(k),
                  child: SizedBox(
                    width: 72,
                    height: 46,
                    child: Center(
                        child: k == '<'
                            ? const Icon(Icons.backspace_outlined,
                                color: Colors.white, size: 20)
                            : _t(k, size: 22)),
                  ),
                ),
            ],
          ),
        const SizedBox(height: 6),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextButton(
              onPressed: () => setState(() {
                _keypad = false;
                _digits = '';
              }),
              child: _t('Back', op: 0.7),
            ),
            const SizedBox(width: 12),
            FilledButton(onPressed: _keypadPay, child: const Text('Pay')),
          ],
        ),
      ],
    );
  }

  Widget _successView() {
    final p = _payee!;
    final card = widget.cards[_cardIdx];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.check_circle_rounded,
              color: Colors.white, size: 64),
          const SizedBox(height: 16),
          _t('You paid ${p.name} (${p.vpa}) ${formatMoney(_paidAmt, 'INR')}',
              size: 18, w: FontWeight.w700),
          const SizedBox(height: 14),
          _t('${card.brand} \u2022\u2022${card.lastFour}', size: 14, op: 0.8),
          const SizedBox(height: 4),
          _t(_when, size: 14, op: 0.8),
          const SizedBox(height: 4),
          _t(_receipt, size: 14, op: 0.8),
          const SizedBox(height: 18),
          FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Done')),
          const SizedBox(height: 14),
          _t('Magpie ledger entry, no real transfer', size: 11, op: 0.55),
        ],
      ),
    );
  }
}
