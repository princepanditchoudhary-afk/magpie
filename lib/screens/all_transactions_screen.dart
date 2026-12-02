import 'package:flutter/cupertino.dart' show CupertinoPageRoute;
import 'package:flutter/material.dart';
import '../widgets/fade_route.dart';
import 'package:flutter/services.dart';
import '../core/app_colors.dart';
import '../core/app_text.dart';
import '../models/transaction_models.dart';
import '../models/wallet_models.dart';
import '../widgets/press_scale.dart';
import '../widgets/brand_badge.dart';
import '../widgets/txn_row.dart';
import '../widgets/vx_notifs.dart';

const _sheetAnim = AnimationStyle(
  duration: Duration(milliseconds: 380),
  reverseDuration: Duration(milliseconds: 260),
  curve: Cubic(0.32, 0.72, 0.0, 1.0),
  reverseCurve: Curves.easeInCubic,
);

({IconData icon, Color fg, Color bg}) _vis(IconData i, Color f, Color b) =>
    (icon: i, fg: f, bg: b);

({IconData icon, Color fg, Color bg}) _visualsFor(String key, ExpenseType type) {
  const tealSoft = Color(0xFFE5F5F3);
  switch (key) {
    case 'grocery':
      return _vis(Icons.local_grocery_store_rounded, AppColors.purple, AppColors.purpleSoft);
    case 'food':
      return _vis(Icons.restaurant_rounded, AppColors.amber, AppColors.pendingAmberSoft);
    case 'taxi':
    case 'transport':
      return _vis(Icons.local_taxi_rounded, AppColors.teal, tealSoft);
    case 'media':
      return _vis(Icons.movie_filter_rounded, AppColors.badgeRed, AppColors.badgeRedSoft);
    case 'income':
      return _vis(Icons.arrow_downward_rounded, AppColors.incomeGreen, AppColors.incomeGreenSoft);
    case 'stock':
      return _vis(Icons.show_chart_rounded, AppColors.incomeGreen, AppColors.incomeGreenSoft);
    case 'forex':
      return _vis(Icons.currency_exchange_rounded, AppColors.purple, AppColors.purpleSoft);
    case 'gold':
      return _vis(Icons.workspace_premium_rounded, AppColors.amber, AppColors.pendingAmberSoft);
    case 'crypto':
      return _vis(Icons.currency_bitcoin_rounded, AppColors.amber, AppColors.pendingAmberSoft);
    case 'broker':
      return _vis(Icons.account_balance_rounded, AppColors.purple, AppColors.purpleSoft);
    case 'fee':
      return _vis(Icons.receipt_long_rounded, AppColors.badgeRed, AppColors.badgeRedSoft);
    case 'sub':
      return _vis(Icons.subscriptions_rounded, AppColors.purple, AppColors.purpleSoft);
    case 'server':
      return _vis(Icons.dns_rounded, AppColors.teal, tealSoft);
    case 'course':
      return _vis(Icons.school_rounded, AppColors.amber, AppColors.pendingAmberSoft);
    case 'wifi':
      return _vis(Icons.wifi_rounded, AppColors.purple, AppColors.purpleSoft);
    default:
      return _vis(
        type == ExpenseType.income
            ? Icons.arrow_downward_rounded
            : Icons.receipt_long_rounded,
        AppColors.purple,
        AppColors.purpleSoft,
      );
  }
}

String _amountText(Txn t) =>
    '${t.type == ExpenseType.income ? '+' : '-'} ${formatMoney(t.amount, t.currency)}';

Color _amountColor(Txn t) =>
    t.type == ExpenseType.income ? AppColors.incomeGreen : AppColors.badgeRed;

Widget _primaryButton(String label, VoidCallback? onTap) {
  final enabled = onTap != null;
  return PressScale(
    onTap: onTap,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      height: 54,
      width: double.infinity,
      decoration: BoxDecoration(
        color: enabled ? AppColors.purple : AppColors.divider,
        borderRadius: BorderRadius.circular(18),
        boxShadow: enabled ? AppColors.purpleShadow : const [],
      ),
      alignment: Alignment.center,
      child: Text(
        label,
        style: AppText.button(color: enabled ? Colors.white : AppColors.textMuted),
      ),
    ),
  );
}

Widget _pill(String label, bool selected, VoidCallback onTap) {
  return PressScale(
    onTap: () {
      HapticFeedback.selectionClick();
      onTap();
    },
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      height: 38,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: selected ? AppColors.purple : AppColors.background,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(
          color: selected ? AppColors.purple : AppColors.divider,
          width: 1,
        ),
      ),
      child: Text(
        label,
        style: AppText.caption(
          color: selected ? Colors.white : AppColors.textSecondary,
        ).copyWith(fontWeight: FontWeight.w600, fontSize: 13),
      ),
    ),
  );
}

Widget _label(String text) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: AppText.caption(color: AppColors.textSecondary)
            .copyWith(fontWeight: FontWeight.w500),
      ),
    );

class _Field extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final TextInputType keyboardType;
  final int? maxLength;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String>? onChanged;
  final TextCapitalization capitalization;

  const _Field({
    required this.controller,
    required this.hint,
    this.keyboardType = TextInputType.text,
    this.maxLength,
    this.inputFormatters,
    this.onChanged,
    this.capitalization = TextCapitalization.sentences,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.divider, width: 1),
      ),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        maxLength: maxLength,
        inputFormatters: inputFormatters,
        onChanged: onChanged,
        textCapitalization: capitalization,
        style: AppText.bodyMedium(),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: AppText.bodyMedium(color: AppColors.textMuted),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          border: InputBorder.none,
          counterText: '',
        ),
      ),
    );
  }
}

class AllTransactionsScreen extends StatefulWidget {
  final List<Txn> txns;
  final List<WalletCard> cards;
  final ValueChanged<List<Txn>> onChanged;

  const AllTransactionsScreen({
    super.key,
    required this.txns,
    required this.cards,
    required this.onChanged,
  });

  static Future<void> open(
    BuildContext context, {
    required List<Txn> txns,
    required List<WalletCard> cards,
    required ValueChanged<List<Txn>> onChanged,
  }) {
    return Navigator.of(context).push(
      FadePageRoute<void>(
        builder: (_) => AllTransactionsScreen(
          txns: txns,
          cards: cards,
          onChanged: onChanged,
        ),
      ),
    );
  }

  @override
  State<AllTransactionsScreen> createState() => _AllTransactionsScreenState();
}

class _AllTransactionsScreenState extends State<AllTransactionsScreen> {
  late List<Txn> _txns;
  TxnCategory? _filter;

  @override
  void initState() {
    super.initState();
    _txns = List.of(widget.txns);
  }

  List<Txn> get _visible => _filter == null
      ? _txns
      : _txns.where((t) => t.category == _filter).toList();

  void _commit() => widget.onChanged(List.of(_txns));

  void _updateTxn(Txn u) {
    setState(() {
      final i = _txns.indexWhere((t) => t.id == u.id);
      if (i != -1) _txns[i] = u;
    });
    _commit();
  }

  void _deleteTxn(String id) {
    setState(() => _txns.removeWhere((t) => t.id == id));
    _commit();
  }

  Future<void> _addNew() async {
    HapticFeedback.selectionClick();
    final label = widget.cards.isEmpty
        ? 'No card'
        : maskedCard(widget.cards.first.brand, widget.cards.first.lastFour);
    final blank = Txn(
      id: 'txn_${DateTime.now().microsecondsSinceEpoch}',
      iconKey: 'receipt',
      title: '',
      subtitle: formatShortDateNow(),
      amount: 0,
      type: ExpenseType.expense,
      category: TxnCategory.bill,
      cardLabel: label,
    );
    final r = await showTxnEditSheet(
      context,
      txn: blank,
      cards: widget.cards,
      isNew: true,
    );
    if (!mounted) return;
    if (r is Txn) {
      setState(() => _txns.insert(0, r));
      _commit();
    }
  }

  void _open(Txn txn) {
    HapticFeedback.selectionClick();
    showTxnDetailSheet(
      context,
      txn: txn,
      cards: widget.cards,
      onChanged: _updateTxn,
      onDelete: _deleteTxn,
    );
  }

  Widget _chip(String label, TxnCategory? cat) {
    final selected = _filter == cat;
    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: PressScale(
        onTap: () {
          HapticFeedback.selectionClick();
          setState(() => _filter = cat);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(horizontal: 18),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? AppColors.purple : AppColors.surface,
            borderRadius: BorderRadius.circular(20),
            boxShadow: selected ? AppColors.purpleShadow : AppColors.softShadow,
          ),
          child: Text(
            label,
            style: AppText.caption(
              color: selected ? Colors.white : AppColors.textSecondary,
            ).copyWith(fontWeight: FontWeight.w600, fontSize: 13),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = _visible;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 20, 22, 0),
              child: Row(
                children: [
                  PressScale(
                    onTap: () => Navigator.of(context).maybePop(),
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        shape: BoxShape.circle,
                        boxShadow: AppColors.softShadow,
                      ),
                      child: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        size: 18,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      'All Transactions',
                      style: AppText.titleSmall().copyWith(fontSize: 22),
                    ),
                  ),
                  PressScale(
                    onTap: _addNew,
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: AppColors.purple,
                        shape: BoxShape.circle,
                        boxShadow: AppColors.purpleShadow,
                      ),
                      child: const Icon(
                        Icons.add_rounded,
                        size: 24,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 22),
                children: [
                  _chip('All', null),
                  _chip('Bills', TxnCategory.bill),
                  _chip('Indian Stocks', TxnCategory.stock),
                  _chip('Forex', TxnCategory.forex),
                  _chip('Crypto', TxnCategory.crypto),
                  _chip('US Stocks', TxnCategory.usStock),
                  _chip('Mutual Funds', TxnCategory.mutualFund),
                  _chip('ETFs', TxnCategory.etf),
                  _chip('F&O / Options', TxnCategory.fno),
                  _chip('Commodities', TxnCategory.commodity),
                  _chip('Subscriptions', TxnCategory.subscription),
                ],
              ),
            ),
            const SizedBox(height: 14),
            if (_filter == null)
              ValueListenableBuilder<List<VxNotif>>(
                valueListenable: VxNotifs.items,
                builder: (_, all, __) => all.isEmpty
                    ? const SizedBox.shrink()
                    : Padding(
                        padding: const EdgeInsets.fromLTRB(22, 0, 22, 12),
                        child: GestureDetector(
                          onTap: () => NotificationsScreen.open(context),
                          child: NotifCard(all.first),
                        ),
                      ),
              ),
            Expanded(
              child: items.isEmpty
                  ? Center(
                      child: Text(
                        'No transactions here yet',
                        style: AppText.caption(),
                      ),
                    )
                  : AnimatedSwitcher(
                      duration: const Duration(milliseconds: 260),
                      child: ListView.builder(
                        key: ValueKey<TxnCategory?>(_filter),
                        physics: const BouncingScrollPhysics(
                          parent: AlwaysScrollableScrollPhysics(),
                        ),
                        padding: const EdgeInsets.fromLTRB(22, 4, 22, 32),
                        itemCount: items.length,
                        itemBuilder: (context, i) => _TxnRow(
                          key: ValueKey('${_filter?.name}_${items[i].id}'),
                          txn: items[i],
                          index: i,
                          onTap: () => _open(items[i]),
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TxnRow extends StatelessWidget {
  final Txn txn;
  final int index;
  final VoidCallback onTap;

  const _TxnRow({
    super.key,
    required this.txn,
    required this.index,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // ignore: unused_local_variable
    final vis = _visualsFor(txn.iconKey, txn.type);
    final delay = (index > 8 ? 8 : index) * 40;

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 300 + delay),
      curve: Curves.easeOutCubic,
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
        child: PressScale(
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
                  decoration: const BoxDecoration(
                    color: Color(0xFFF2F2F7),
                    shape: BoxShape.circle,
                  ),
                  child: txn.logoKey != null
                      ? ClipOval(
                          child: BrandBadge(logoKey: txn.logoKey!, size: 44),
                        )
                      : Icon(
                          txnIconFor(txn.iconKey, txn.category, txn.type),
                          color: AppColors.textPrimary,
                          size: 21,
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
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(
                            Icons.credit_card_rounded,
                            size: 13,
                            color: AppColors.textMuted,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              txn.cardLabel,
                              style: AppText.caption(color: AppColors.textMuted)
                                  .copyWith(fontSize: 11.5),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  _amountText(txn),
                  style: AppText.bodyMedium(color: _amountColor(txn))
                      .copyWith(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Future<void> showTxnDetailSheet(
  BuildContext context, {
  required Txn txn,
  required List<WalletCard> cards,
  required ValueChanged<Txn> onChanged,
  ValueChanged<String>? onDelete,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    sheetAnimationStyle: _sheetAnim,
    builder: (_) => _TxnDetailSheet(
      txn: txn,
      cards: cards,
      onChanged: onChanged,
      onDelete: onDelete,
    ),
  );
}

Future<Object?> showTxnEditSheet(
  BuildContext context, {
  required Txn txn,
  required List<WalletCard> cards,
  required bool isNew,
}) {
  return showModalBottomSheet<Object?>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    sheetAnimationStyle: _sheetAnim,
    builder: (_) => _TxnEditSheet(txn: txn, cards: cards, isNew: isNew),
  );
}

class _TxnDetailSheet extends StatefulWidget {
  final Txn txn;
  final List<WalletCard> cards;
  final ValueChanged<Txn> onChanged;
  final ValueChanged<String>? onDelete;

  const _TxnDetailSheet({
    required this.txn,
    required this.cards,
    required this.onChanged,
    this.onDelete,
  });

  @override
  State<_TxnDetailSheet> createState() => _TxnDetailSheetState();
}

class _TxnDetailSheetState extends State<_TxnDetailSheet> {
  late Txn _txn;

  @override
  void initState() {
    super.initState();
    _txn = widget.txn;
  }

  Future<void> _edit() async {
    HapticFeedback.selectionClick();
    final r = await showTxnEditSheet(
      context,
      txn: _txn,
      cards: widget.cards,
      isNew: false,
    );
    if (!mounted) return;
    if (r is Txn) {
      widget.onChanged(r);
      setState(() => _txn = r);
    } else if (r == 'delete') {
      widget.onDelete?.call(_txn.id);
      Navigator.of(context).pop();
    }
  }

  Widget _infoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppText.caption(color: AppColors.textSecondary)),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            style: AppText.bodyMedium().copyWith(fontSize: 14),
            textAlign: TextAlign.right,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final vis = _visualsFor(_txn.iconKey, _txn.type);
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: const EdgeInsets.only(left: 24, right: 24, top: 14, bottom: 28),
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.textMuted.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 22),
            Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: vis.bg,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: _txn.logoKey != null
                      ? BrandBadge(logoKey: _txn.logoKey!, size: 52)
                      : Icon(vis.icon, color: vis.fg, size: 24),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _txn.title,
                        style: AppText.bodyMedium(),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(_txn.subtitle, style: AppText.caption()),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Text(
              _amountText(_txn),
              style: AppText.titleLarge().copyWith(color: _amountColor(_txn)),
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                children: [
                  _infoRow('Category', categoryLabel(_txn.category)),
                  const SizedBox(height: 12),
                  _infoRow('Paid with', _txn.cardLabel),
                  if (_txn.note.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    _infoRow('Note', _txn.note),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 22),
            _primaryButton('Edit', _edit),
          ],
        ),
      ),
    );
  }
}

class _TxnEditSheet extends StatefulWidget {
  final Txn txn;
  final List<WalletCard> cards;
  final bool isNew;

  const _TxnEditSheet({
    required this.txn,
    required this.cards,
    required this.isNew,
  });

  @override
  State<_TxnEditSheet> createState() => _TxnEditSheetState();
}

class _TxnEditSheetState extends State<_TxnEditSheet> {
  late final TextEditingController _title;
  late final TextEditingController _amount;
  late final TextEditingController _date;
  late final TextEditingController _note;
  final _other = TextEditingController();
  late TxnCategory _category;
  late ExpenseType _type;
  late String _currency;
  String? _selectedLabel;
  String? _logoKey;

  @override
  void initState() {
    super.initState();
    final t = widget.txn;
    _title = TextEditingController(text: t.title);
    _amount = TextEditingController(
      text: t.amount == 0 ? '' : t.amount.toStringAsFixed(2),
    );
    _date = TextEditingController(text: t.subtitle);
    _note = TextEditingController(text: t.note);
    _category = t.category;
    _type = t.type == ExpenseType.income
        ? ExpenseType.income
        : ExpenseType.expense;
    _currency = t.currency;
    _selectedLabel = t.cardLabel;
    _logoKey = t.logoKey;
  }

  @override
  void dispose() {
    _title.dispose();
    _amount.dispose();
    _date.dispose();
    _note.dispose();
    _other.dispose();
    super.dispose();
  }

  double? get _amountValue =>
      double.tryParse(_amount.text.replaceAll(',', '').trim());

  bool get _canSave =>
      _title.text.trim().isNotEmpty && (_amountValue ?? 0) > 0;

  void _save() {
    if (!_canSave) return;
    final other = _other.text.trim();
    final label = other.length == 4
        ? maskedCard('CARD', other)
        : (_selectedLabel ?? widget.txn.cardLabel);
    final type =
        _category == TxnCategory.income ? ExpenseType.income : _type;
    final iconKey = _category == widget.txn.category
        ? widget.txn.iconKey
        : defaultIconFor(_category);
    HapticFeedback.mediumImpact();
    Navigator.of(context).pop(
      widget.txn.copyWith(
        iconKey: iconKey,
        title: _title.text.trim(),
        subtitle: _date.text.trim().isEmpty
            ? formatShortDateNow()
            : _date.text.trim(),
        amount: _amountValue,
        type: type,
        category: _category,
        cardLabel: label,
        currency: _currency,
        note: _note.text.trim(),
        logoKey: _logoKey,
      ),
    );
  }

  Widget _cardOption(WalletCard c) {
    final label = maskedCard(c.brand, c.lastFour);
    final selected = _selectedLabel == label && _other.text.isEmpty;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: PressScale(
        onTap: () {
          HapticFeedback.selectionClick();
          setState(() {
            _selectedLabel = label;
            _other.clear();
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? AppColors.purple : AppColors.divider,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.credit_card_rounded,
                size: 20,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: 10),
              Expanded(child: Text(label, style: AppText.bodyMedium())),
              if (selected)
                const Icon(
                  Icons.check_circle_rounded,
                  size: 20,
                  color: AppColors.purple,
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.92,
      ),
      child: Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        padding: EdgeInsets.only(
          left: 24,
          right: 24,
          top: 14,
          bottom: MediaQuery.of(context).viewInsets.bottom + 28,
        ),
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.textMuted.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 22),
              Text(
                widget.isNew ? 'New Entry' : 'Edit Entry',
                style: AppText.titleLarge(),
              ),
              const SizedBox(height: 20),
              _label('Title'),
              _Field(
                controller: _title,
                hint: 'e.g. NIFTY Options Profit',
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 16),
              _label('Amount'),
              _Field(
                controller: _amount,
                hint: '0.00',
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                ],
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _pill('\u20B9 INR', _currency == 'INR',
                      () => setState(() => _currency = 'INR')),
                  _pill('\$ USD', _currency == 'USD',
                      () => setState(() => _currency = 'USD')),
                ],
              ),
              const SizedBox(height: 16),
              _label('Type'),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _pill('Profit / Credit', _type == ExpenseType.income,
                      () => setState(() => _type = ExpenseType.income)),
                  _pill('Loss / Expense', _type == ExpenseType.expense,
                      () => setState(() {
                            _type = ExpenseType.expense;
                            if (_category == TxnCategory.income) {
                              _category = TxnCategory.bill;
                            }
                          })),
                ],
              ),
              const SizedBox(height: 16),
              _label('Category'),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final c in TxnCategory.values)
                    _pill(categoryLabel(c), _category == c, () {
                      setState(() {
                        _category = c;
                        if (c == TxnCategory.income) {
                          _type = ExpenseType.income;
                        }
                      });
                    }),
                ],
              ),
              const SizedBox(height: 16),
              _label('Date & time'),
              _Field(controller: _date, hint: 'Nov 25 \u00b7 3:25 PM'),
              const SizedBox(height: 16),
              _label('Logo (optional)'),
              SizedBox(
                height: 64,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  children: [
                    for (final k in kBrandKeys)
                      Padding(
                        padding: const EdgeInsets.only(right: 10),
                        child: PressScale(
                          onTap: () {
                            HapticFeedback.selectionClick();
                            setState(() => _logoKey = _logoKey == k ? null : k);
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            padding: const EdgeInsets.all(3),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: _logoKey == k
                                    ? AppColors.purple
                                    : Colors.transparent,
                                width: 2,
                              ),
                            ),
                            child: BrandBadge(logoKey: k, size: 48),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _label('Note'),
              _Field(controller: _note, hint: 'e.g. NIFTY 24500 CE'),
              const SizedBox(height: 16),
              _label('Paid with'),
              ...widget.cards.map(_cardOption),
              const SizedBox(height: 4),
              _label('Or enter any card (last 4 digits)'),
              _Field(
                controller: _other,
                hint: '0000',
                keyboardType: TextInputType.number,
                maxLength: 4,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                capitalization: TextCapitalization.none,
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 24),
              _primaryButton(
                widget.isNew ? 'Add' : 'Save',
                _canSave ? _save : null,
              ),
              const SizedBox(height: 14),
              Center(
                child: GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: Text(
                    'Cancel',
                    style: AppText.caption(color: AppColors.textSecondary)
                        .copyWith(fontWeight: FontWeight.w600),
                  ),
                ),
              ),
              if (!widget.isNew) ...[
                const SizedBox(height: 16),
                Center(
                  child: GestureDetector(
                    onTap: () {
                      HapticFeedback.mediumImpact();
                      Navigator.of(context).pop('delete');
                    },
                    child: Text(
                      'Delete',
                      style: AppText.caption(color: AppColors.badgeRed)
                          .copyWith(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
