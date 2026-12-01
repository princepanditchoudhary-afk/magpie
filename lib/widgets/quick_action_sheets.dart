import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/app_colors.dart';
import '../core/app_text.dart';
import '../models/transaction_models.dart';
import '../models/wallet_models.dart';
import 'press_scale.dart';

class QuickTxnResult {
  final Txn txn;
  final String? cardId;
  final double balanceDelta;
  final String message;
  const QuickTxnResult({
    required this.txn,
    this.cardId,
    this.balanceDelta = 0,
    required this.message,
  });
}

Future<void> _present(BuildContext context, Widget sheet) {
  return showModalBottomSheet<void>(
    sheetAnimationStyle: const AnimationStyle(
      duration: Duration(milliseconds: 380),
      reverseDuration: Duration(milliseconds: 260),
      curve: Cubic(0.32, 0.72, 0.0, 1.0),
      reverseCurve: Curves.easeInCubic,
    ),
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => sheet,
  );
}

Future<void> showSendMoneySheet(
  BuildContext context, {
  required List<WalletCard> cards,
  required void Function(QuickTxnResult) onDone,
}) =>
    _present(context,
        _MoneySheet(mode: _MoneyMode.send, cards: cards, onDone: onDone));

Future<void> showRequestMoneySheet(
  BuildContext context, {
  required List<WalletCard> cards,
  required void Function(QuickTxnResult) onDone,
}) =>
    _present(context,
        _MoneySheet(mode: _MoneyMode.request, cards: cards, onDone: onDone));

Future<void> showTopUpSheet(
  BuildContext context, {
  required List<WalletCard> cards,
  required void Function(QuickTxnResult) onDone,
}) =>
    _present(context,
        _MoneySheet(mode: _MoneyMode.topUp, cards: cards, onDone: onDone));

Future<void> showMoreActionsSheet(
  BuildContext context, {
  required VoidCallback onAddExpense,
  required VoidCallback onAddIncome,
  required VoidCallback onAddCard,
  required VoidCallback onAllTransactions,
  required VoidCallback onSettings,
  required VoidCallback onSeedVault,
}) =>
    _present(
      context,
      _MoreSheet(
        onAddExpense: onAddExpense,
        onAddIncome: onAddIncome,
        onAddCard: onAddCard,
        onAllTransactions: onAllTransactions,
        onSettings: onSettings,
        onSeedVault: onSeedVault,
      ),
    );

// ---------- shared pieces ----------

class _SheetFrame extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget child;

  const _SheetFrame({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(22, 12, 22, 22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.divider,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: const BoxDecoration(
                        color: AppColors.purpleSoft,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(icon, color: AppColors.purple, size: 22),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(title, style: AppText.titleMedium()),
                          const SizedBox(height: 2),
                          Text(subtitle, style: AppText.caption()),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                child,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Widget _label(String text) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(text, style: AppText.bodyMedium(color: AppColors.textSecondary)),
    );

Widget _input({
  required TextEditingController controller,
  required String hint,
  TextInputType? keyboardType,
  ValueChanged<String>? onChanged,
  TextCapitalization cap = TextCapitalization.none,
  List<TextInputFormatter>? formatters,
}) {
  OutlineInputBorder border(Color c, double w) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: c, width: w),
      );
  return TextField(
    controller: controller,
    keyboardType: keyboardType,
    textCapitalization: cap,
    inputFormatters: formatters,
    onChanged: onChanged,
    style: AppText.body(),
    cursorColor: AppColors.purple,
    decoration: InputDecoration(
      hintText: hint,
      hintStyle: AppText.body(color: AppColors.textMuted),
      filled: true,
      fillColor: AppColors.background,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: border(Colors.transparent, 0),
      enabledBorder: border(Colors.transparent, 0),
      focusedBorder: border(AppColors.purple, 1.5),
    ),
  );
}

Widget _pill(String label, bool selected, VoidCallback onTap) {
  return PressScale(
    onTap: onTap,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      decoration: BoxDecoration(
        color: selected ? AppColors.purple : AppColors.background,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        label,
        style: AppText.bodyMedium(
            color: selected ? Colors.white : AppColors.textPrimary),
      ),
    ),
  );
}

Widget _cardTile(WalletCard c, bool selected, VoidCallback onTap) {
  return PressScale(
    onTap: onTap,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      margin: const EdgeInsets.only(right: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: selected ? AppColors.purpleSoft : AppColors.background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: selected ? AppColors.purple : Colors.transparent,
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(maskedCard(c.brand, c.lastFour), style: AppText.bodyMedium()),
          const SizedBox(height: 2),
          Text(formatCurrency(c.balance), style: AppText.caption()),
        ],
      ),
    ),
  );
}

Widget _primary(String label, bool enabled, VoidCallback onTap) {
  return PressScale(
    onTap: enabled ? onTap : null,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      height: 54,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: enabled ? AppColors.purple : AppColors.divider,
        borderRadius: BorderRadius.circular(18),
        boxShadow: enabled ? AppColors.purpleShadow : null,
      ),
      child: Text(
        label,
        style: AppText.button(color: enabled ? Colors.white : AppColors.textMuted),
      ),
    ),
  );
}

Widget _banner(String text) {
  return Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: AppColors.purpleSoft,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.info_outline_rounded,
            size: 18, color: AppColors.purple),
        const SizedBox(width: 10),
        Expanded(
          child: Text(text, style: AppText.caption(color: AppColors.purpleDark)),
        ),
      ],
    ),
  );
}

// ---------- Send / Request / TopUp ----------

enum _MoneyMode { send, request, topUp }

class _MoneySheet extends StatefulWidget {
  final _MoneyMode mode;
  final List<WalletCard> cards;
  final void Function(QuickTxnResult) onDone;

  const _MoneySheet({
    required this.mode,
    required this.cards,
    required this.onDone,
  });

  @override
  State<_MoneySheet> createState() => _MoneySheetState();
}

class _MoneySheetState extends State<_MoneySheet> {
  final _name = TextEditingController();
  final _amount = TextEditingController();
  final _note = TextEditingController();
  String _currency = 'USD';
  String _source = 'Bank';
  String? _cardId;

  @override
  void initState() {
    super.initState();
    if (widget.cards.isNotEmpty) _cardId = widget.cards.last.id;
  }

  @override
  void dispose() {
    _name.dispose();
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  bool get _isSend => widget.mode == _MoneyMode.send;
  bool get _isTopUp => widget.mode == _MoneyMode.topUp;
  bool get _needsCard => widget.mode != _MoneyMode.request;
  bool get _needsName => widget.mode != _MoneyMode.topUp;

  double get _value =>
      double.tryParse(_amount.text.trim().replaceAll(',', '')) ?? 0;

  WalletCard? get _card {
    for (final c in widget.cards) {
      if (c.id == _cardId) return c;
    }
    return null;
  }

  String? get _error {
    if (_value <= 0) return null;
    final c = _card;
    if (_isSend && _currency == 'USD' && c != null && _value > c.balance) {
      return 'Not enough balance on this card.';
    }
    return null;
  }

  bool get _valid {
    if (_value <= 0) return false;
    if (_needsName && _name.text.trim().isEmpty) return false;
    if (_needsCard && _card == null) return false;
    return _error == null;
  }

  Future<void> _submit() async {
    if (!_valid) return;
    final amt = _value;
    final name = _name.text.trim();
    final note = _note.text.trim();
    final card = _card;
    final money = formatMoney(amt, _currency);
    final id = 'txn_${DateTime.now().microsecondsSinceEpoch}';
    final now = formatShortDateNow();
    final usd = _currency == 'USD';

    if (_isSend) {
      if (card == null) return;
      final txn = Txn(
        id: id,
        iconKey: 'receipt',
        title: 'Sent to $name',
        subtitle: now,
        amount: amt,
        type: ExpenseType.expense,
        category: TxnCategory.bill,
        cardLabel: maskedCard(card.brand, card.lastFour),
        currency: _currency,
        note: note.isEmpty ? 'Demo transfer' : note,
      );
      Navigator.of(context).pop();
      widget.onDone(QuickTxnResult(
        txn: txn,
        cardId: card.id,
        balanceDelta: usd ? -amt : 0,
        message: 'Recorded $money to $name (demo)',
      ));
    } else if (_isTopUp) {
      if (card == null) return;
      final label = maskedCard(card.brand, card.lastFour);
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
          title: Text('Confirm top-up', style: AppText.titleSmall()),
          content: Text(
            'Add $money to $label via $_source?\n\nThis is a demo. No real money is moved.',
            style: AppText.body(),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text('Cancel',
                  style: AppText.bodyMedium(color: AppColors.textSecondary)),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text('Add Money',
                  style: AppText.bodyMedium(color: AppColors.purple)),
            ),
          ],
        ),
      );
      if (ok != true || !mounted) return;
      final txn = Txn(
        id: id,
        iconKey: 'broker',
        title: 'Wallet TopUp',
        subtitle: now,
        amount: amt,
        type: ExpenseType.income,
        category: TxnCategory.income,
        cardLabel: label,
        currency: _currency,
        note: 'Demo top-up via $_source. No real money moved.',
      );
      Navigator.of(context).pop();
      widget.onDone(QuickTxnResult(
        txn: txn,
        cardId: card.id,
        balanceDelta: usd ? amt : 0,
        message: '$money added (demo)',
      ));
    } else {
      final txn = Txn(
        id: id,
        iconKey: 'income',
        title: 'Request from $name',
        subtitle: '$now \u00b7 Pending',
        amount: amt,
        type: ExpenseType.pendingRequest,
        category: TxnCategory.income,
        cardLabel: 'Pending request',
        currency: _currency,
        note: note.isEmpty ? 'Not received yet' : note,
      );
      Navigator.of(context).pop();
      widget.onDone(QuickTxnResult(
        txn: txn,
        message: 'Request for $money created. Not received yet.',
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final IconData icon;
    final String title;
    final String subtitle;
    final String button;
    final String nameLabel;
    final String banner;
    if (_isSend) {
      icon = Icons.send_rounded;
      title = 'Send Money';
      subtitle = 'Demo transfer';
      button = 'Send (demo)';
      nameLabel = 'Recipient name';
      banner =
          'Demo only. This records a local transaction. No real bank transfer happens.';
    } else if (_isTopUp) {
      icon = Icons.arrow_upward_rounded;
      title = 'Add Money';
      subtitle = 'Demo top-up';
      button = 'Review & Add';
      nameLabel = '';
      banner =
          'Demo only. No real card or bank is charged. Only your local card balance changes.';
    } else {
      icon = Icons.download_rounded;
      title = 'Request Money';
      subtitle = 'Creates a pending request';
      button = 'Create Request';
      nameLabel = 'Request from';
      banner =
          'A request stays pending. It is not counted as received money.';
    }

    final err = _error;
    return _SheetFrame(
      icon: icon,
      title: title,
      subtitle: subtitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          _banner(banner),
          const SizedBox(height: 18),
          if (_needsName) ...[
            _label(nameLabel),
            _input(
              controller: _name,
              hint: 'e.g. Alex Rivera',
              cap: TextCapitalization.words,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 16),
          ],
          _label('Amount'),
          Row(
            children: [
              Expanded(
                child: _input(
                  controller: _amount,
                  hint: '0.00',
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  formatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                  ],
                  onChanged: (_) => setState(() {}),
                ),
              ),
              const SizedBox(width: 10),
              _pill('USD', _currency == 'USD',
                  () => setState(() => _currency = 'USD')),
              _pill('INR', _currency == 'INR',
                  () => setState(() => _currency = 'INR')),
            ],
          ),
          if (err != null) ...[
            const SizedBox(height: 8),
            Text(err, style: AppText.caption(color: AppColors.badgeRed)),
          ],
          if (_currency == 'INR' && _needsCard) ...[
            const SizedBox(height: 8),
            Text(
              'INR is recorded in history only. Card balance (USD) is not changed.',
              style: AppText.caption(),
            ),
          ],
          const SizedBox(height: 16),
          if (_needsCard) ...[
            _label(_isSend ? 'Pay from' : 'Add to card'),
            if (widget.cards.isEmpty)
              Text('Add a card first from More \u2192 Add Card.',
                  style: AppText.caption())
            else
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: widget.cards.reversed
                      .map((c) => _cardTile(c, c.id == _cardId,
                          () => setState(() => _cardId = c.id)))
                      .toList(),
                ),
              ),
            const SizedBox(height: 16),
          ],
          if (_isTopUp) ...[
            _label('Funding source'),
            Row(
              children: ['Bank', 'UPI', 'Cash']
                  .map((s) => _pill(s, _source == s,
                      () => setState(() => _source = s)))
                  .toList(),
            ),
            const SizedBox(height: 16),
          ] else ...[
            _label('Note (optional)'),
            _input(
              controller: _note,
              hint: 'What is this for?',
              cap: TextCapitalization.sentences,
            ),
            const SizedBox(height: 16),
          ],
          const SizedBox(height: 4),
          _primary(button, _valid, _submit),
        ],
      ),
    );
  }
}

// ---------- More ----------

class _MoreSheet extends StatelessWidget {
  final VoidCallback onAddExpense;
  final VoidCallback onAddIncome;
  final VoidCallback onAddCard;
  final VoidCallback onAllTransactions;
  final VoidCallback onSettings;
  final VoidCallback onSeedVault;

  const _MoreSheet({
    required this.onAddExpense,
    required this.onAddIncome,
    required this.onAddCard,
    required this.onAllTransactions,
    required this.onSettings,
    required this.onSeedVault,
  });

  Widget _tile(BuildContext context, IconData icon, String label, String sub,
      VoidCallback action) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: PressScale(
        onTap: () {
          Navigator.of(context).pop();
          action();
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: const BoxDecoration(
                  color: AppColors.surface,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: AppColors.purple, size: 21),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: AppText.titleSmall()),
                    const SizedBox(height: 1),
                    Text(sub, style: AppText.caption()),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded,
                  color: AppColors.textMuted),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return _SheetFrame(
      icon: Icons.more_horiz_rounded,
      title: 'More Actions',
      subtitle: 'Shortcuts to your wallet tools',
      child: Column(
        children: [
          _tile(context, Icons.shopping_bag_outlined, 'Add Expense',
              'Record money you spent', onAddExpense),
          _tile(context, Icons.savings_outlined, 'Add Income',
              'Record money you earned', onAddIncome),
          _tile(context, Icons.credit_card_rounded, 'Add Card',
              'Add a new wallet card', onAddCard),
          _tile(context, Icons.receipt_long_rounded, 'All Transactions',
              'Browse, filter and edit', onAllTransactions),
          _tile(context, Icons.key_rounded, 'Seed Vault',
              'Keep your seed code and password', onSeedVault),
          _tile(context, Icons.settings_outlined, 'Settings',
              'Profile and preferences', onSettings),
        ],
      ),
    );
  }
}
