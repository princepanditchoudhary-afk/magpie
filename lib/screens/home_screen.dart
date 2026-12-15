import '../widgets/vx_notifs.dart';
import 'dart:async';
import 'dart:io';
import 'seed_vault_screen.dart';
import '../widgets/fade_slide_in.dart';
import '../widgets/app_lifecycle_saver.dart';
import 'dart:convert';
import 'package:flutter/material.dart';
import '../widgets/success_check.dart';
import '../widgets/receipt_sheet.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/app_colors.dart';
import '../core/app_text.dart';
import '../widgets/card_stack.dart';
import '../widgets/quick_actions.dart';
import '../models/wallet_models.dart';
import '../widgets/add_card_sheet.dart';
import '../widgets/edit_card_sheet.dart';
import '../models/transaction_models.dart';
import '../widgets/txn_row.dart';
import 'all_transactions_screen.dart';
import '../widgets/card_detail_sheet.dart';
import 'settings_screen.dart';
import '../widgets/quick_action_sheets.dart';
import '../core/wallet_store.dart';
import '../widgets/floating_nav_bar.dart';
import 'stats_screen.dart';
import '../core/app_settings.dart';
import '../widgets/loading_sheet.dart';
import '../magpie_pay/pay_sheet.dart';
import '../widgets/image_source_sheet.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<WalletCard> _cards = const [
    WalletCard(
      id: 'c1',
      brand: 'VISA',
      lastFour: '9312',
      holder: 'dailyflutterui',
      balance: 12440.00,
      expiry: '03/27',
      colorIndex: 0,
    ),
    WalletCard(
      id: 'c2',
      brand: 'MASTERCARD',
      lastFour: '2585',
      holder: 'dailyflutterui',
      balance: 8350.50,
      expiry: '11/25',
      colorIndex: 1,
    ),
    WalletCard(
      id: 'c3',
      brand: 'VISA',
      lastFour: '7845',
      holder: 'dailyflutterui',
      balance: 56782.80,
      expiry: '08/26',
      colorIndex: 2,
    ),
  ];


  late List<WalletCard> _mutableCards;
  bool _dragging = false;
  late List<Txn> _txns;

  void _onThemeChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    themeModeNotifier.removeListener(_onThemeChanged);
    VxNotifs.onTxn = null;
    _saveTimer?.cancel();
    _writeIfChanged();
    super.dispose();
  }

  bool _loaded = false;
  String _lastSaved = '';

  String _snapshot() => jsonEncode({
        'c': _mutableCards.map((e) => e.toJson()).toList(),
        't': _txns.map((e) => e.toJson()).toList(),
      });

  Future<void> _loadSaved() async {
    try {
      final cards = await WalletStore.loadSavedCards();
      final txns = await WalletStore.loadSavedTxns();
      if (!mounted) return;
      setState(() {
        if (cards != null) _mutableCards = cards;
        if (txns != null) _txns = txns;
      });
    } catch (_) {}
    _loaded = true;
    _lastSaved = _snapshot();
  }

  @override
  void setState(VoidCallback fn) {
    super.setState(fn);
    _persist();
  }

  Timer? _saveTimer;

  String? _profilePhotoPath;
  static const String _profilePhotoKey = 'magpie_profile_photo_v1';

  void _persist() {
    if (!_loaded) return;
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 700), _writeIfChanged);
  }

  void _writeIfChanged() {
    if (!_loaded) return;
    final snap = _snapshot();
    if (snap == _lastSaved) return;
    _lastSaved = snap;
    WalletStore.saveCards(_mutableCards);
    WalletStore.saveTxns(_txns);
  }

  void _flushSave() {
    _saveTimer?.cancel();
    if (!_loaded) return;
    _lastSaved = _snapshot();
    WalletStore.saveCards(_mutableCards);
    WalletStore.saveTxns(_txns);
  }

  void _openAllTransactions() {
    HapticFeedback.selectionClick();
    AllTransactionsScreen.open(
      context,
      txns: _txns,
      cards: _mutableCards,
      onChanged: (updated) => setState(() => _txns = updated),
    );
  }

  void _openTxnDetail(Txn txn) {
    HapticFeedback.selectionClick();
    showTxnDetailSheet(
      context,
      txn: txn,
      cards: _mutableCards,
      onChanged: (updated) => setState(() {
        final i = _txns.indexWhere((t) => t.id == updated.id);
        if (i != -1) _txns[i] = updated;
      }),
      onDelete: (id) => setState(() => _txns.removeWhere((t) => t.id == id)),
    );
  }

  @override
  void initState() {
    super.initState();
    VxNotifs.onTxn = _addAlertTxn;
    WidgetsBinding.instance.addPostFrameCallback((_) => VxNotifs.start(context));
    _mutableCards = List.from(_cards);
    _txns = List.of(kSampleTxns);
    _loadSaved();
    _loadProfilePhoto();
    themeModeNotifier.addListener(_onThemeChanged);
  }

  Future<void> _loadProfilePhoto() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final path = prefs.getString(_profilePhotoKey);
      if (!mounted) return;
      if (path != null && path.isNotEmpty && File(path).existsSync()) {
        setState(() => _profilePhotoPath = path);
      }
    } catch (_) {}
  }

  Future<void> _saveProfilePhoto(String? path) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (path == null || path.isEmpty) {
        await prefs.remove(_profilePhotoKey);
      } else {
        await prefs.setString(_profilePhotoKey, path);
      }
    } catch (_) {}
  }

  Future<void> _pickProfilePhoto() async {
    HapticFeedback.selectionClick();
    final hasPhoto = _profilePhotoPath != null && _profilePhotoPath!.isNotEmpty;
    final picked = await showPickPhotoFlow(
      context,
      prefix: 'profile',
      hasExistingPhoto: hasPhoto,
      previousPhotoPath: _profilePhotoPath,
      onRemovePhoto: () {
        if (!mounted) return;
        setState(() => _profilePhotoPath = null);
        _saveProfilePhoto(null);
      },
    );
    if (!mounted) return;
    if (picked != null && picked.isNotEmpty) {
      setState(() => _profilePhotoPath = picked);
      _saveProfilePhoto(picked);
    }
  }

  void _openAddCard() {
    HapticFeedback.lightImpact();
    showModalBottomSheet(
      sheetAnimationStyle: const AnimationStyle(duration: Duration(milliseconds: 380), reverseDuration: Duration(milliseconds: 260), curve: Cubic(0.32, 0.72, 0.0, 1.0), reverseCurve: Curves.easeInCubic),
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AddCardSheet(
        onCardAdded: (data) {
          _addCardWithLoader(() {
            _mutableCards.add(WalletCard(
              id: 'c${DateTime.now().microsecondsSinceEpoch}',
              brand: data.brand,
              lastFour: data.lastFour,
              holder: data.holder,
              balance: 0.0,
              expiry: data.expiry,
              colorIndex: _mutableCards.length % AppColors.cardPalettes.length,
            ));
          });
        },
      ),
    );
  }


  void _addAlertTxn(Txn t) {
    if (!mounted) return;
    setState(() => _txns.insert(0, t));
    try {
      WalletStore.saveTxns(_txns);
    } catch (_) {}
  }

  void _recordQuickTxn(QuickTxnResult r) {
    setState(() {
      _txns.insert(0, r.txn);
      final id = r.cardId;
      if (id != null && r.balanceDelta != 0) {
        final i = _mutableCards.indexWhere((c) => c.id == id);
        if (i != -1) {
          _mutableCards[i] = _mutableCards[i]
              .copyWith(balance: _mutableCards[i].balance + r.balanceDelta);
        }
      }
    });
    HapticFeedback.mediumImpact();
    showReceipt(context, r.txn, r.message);
    if (r.txn.type != ExpenseType.pendingRequest) {
      final inc = r.txn.type == ExpenseType.income;
      final kind = r.txn.category == TxnCategory.crypto ? 'Crypto' : 'Payments';
      Future<void>.delayed(const Duration(milliseconds: 1000), () {
        VxNotifs.push(
          inc ? Icons.south_west_rounded : Icons.north_east_rounded,
          kind,
          inc ? 'Money received' : 'Payment sent',
          r.message,
        );
      });
    }
  }

  void _openMagpiePay() {
    HapticFeedback.selectionClick();
    showMagpiePay(context,
        cards: List.of(_mutableCards), onPaid: _recordMagpiePay);
  }

  void _recordMagpiePay(Txn t, String cardId, double amount) {
    setState(() {
      _txns.insert(0, t);
      final i = _mutableCards.indexWhere((c) => c.id == cardId);
      if (i != -1) {
        _mutableCards[i] = _mutableCards[i]
            .copyWith(balance: _mutableCards[i].balance - amount);
      }
    });
    _flushSave();
  }

  void _openSend() {
    HapticFeedback.selectionClick();
    showSendMoneySheet(context,
        cards: List.of(_mutableCards), onDone: _recordQuickTxn);
  }

  void _openRequest() {
    HapticFeedback.selectionClick();
    showRequestMoneySheet(context,
        cards: List.of(_mutableCards), onDone: _recordQuickTxn);
  }

  void _openTopUp() {
    HapticFeedback.selectionClick();
    showTopUpSheet(context,
        cards: List.of(_mutableCards), onDone: _recordQuickTxn);
  }

  void _openMore() {
    HapticFeedback.selectionClick();
    showMoreActionsSheet(
      context,
      onAddExpense: () => _quickAddTxn(ExpenseType.expense),
      onAddIncome: () => _quickAddTxn(ExpenseType.income),
      onAddCard: _openAddCard,
      onAllTransactions: _openAllTransactions,
      onSettings: () => SettingsScreen.open(context),
      onSeedVault: () => SeedVaultScreen.open(context),
    );
  }

  Future<void> _quickAddTxn(ExpenseType type) async {
    final isIncome = type == ExpenseType.income;
    final label = _mutableCards.isEmpty
        ? 'No card'
        : maskedCard(_mutableCards.last.brand, _mutableCards.last.lastFour);
    final blank = Txn(
      id: 'txn_${DateTime.now().microsecondsSinceEpoch}',
      iconKey: isIncome ? 'income' : 'receipt',
      title: '',
      subtitle: formatShortDateNow(),
      amount: 0,
      type: type,
      category: isIncome ? TxnCategory.income : TxnCategory.bill,
      cardLabel: label,
    );
    final r = await showTxnEditSheet(
      context,
      txn: blank,
      cards: _mutableCards,
      isNew: true,
    );
    if (!mounted) return;
    if (r is Txn) setState(() => _txns.insert(0, r));
  }

  Widget _withNav(Widget content) {
    final bottom = MediaQuery.of(context).padding.bottom;
    return Stack(
      children: [
        content,
        Positioned(
          left: 0,
          right: 0,
          bottom: bottom + 14,
          child: Center(
            child: FloatingNavBar(
              selectedIndex: 0,
              onSelect: (i) {
                if (i == 1) _openAllTransactions();
                if (i == 2) StatsScreen.open(context, txns: _txns);
                if (i == 3) SettingsScreen.open(context);
              },
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _addCardWithLoader(VoidCallback add) async {
    await Future<void>.delayed(const Duration(milliseconds: 320));
    if (!mounted) return;
    await runWithLoader(
      context,
      task: () {
        if (mounted) setState(add);
      },
    );
    if (!mounted) return;
    showSuccessCheck(context, 'Card Added Successfully');
  }

  void _openCardDetail(WalletCard card) {
    showCardDetailSheet(context, card, () => _bringToFront(card));
  }

  void _bringToFront(WalletCard card) {
    setState(() {
      _mutableCards.removeWhere((item) => item.id == card.id);
      _mutableCards.add(card);
    });
  }

  void _cycleFrontToBack() {
    if (_mutableCards.length < 2) return;
    setState(() {
      final front = _mutableCards.removeLast();
      _mutableCards.insert(0, front);
    });
  }

  void _openEditCard(WalletCard card) {
    HapticFeedback.lightImpact();
    showModalBottomSheet(
      sheetAnimationStyle: const AnimationStyle(duration: Duration(milliseconds: 380), reverseDuration: Duration(milliseconds: 260), curve: Cubic(0.32, 0.72, 0.0, 1.0), reverseCurve: Curves.easeInCubic),
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => EditCardSheet(
        profilePhotoPath: _profilePhotoPath,
        onPickProfile: () async {
          await _pickProfilePhoto();
          return _profilePhotoPath;
        },
        card: card,
        onSave: (updated) {
          setState(() {
            final index = _mutableCards.indexWhere(
              (item) => item.id == card.id,
            );
            if (index != -1) _mutableCards[index] = updated;
          });
        },
        onDelete: () {
          setState(() {
            _mutableCards.removeWhere((item) => item.id == card.id);
          });
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppLifecycleSaver(
      onPause: _flushSave,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
      value: themeModeNotifier.value == ThemeMode.dark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: _withNav(SafeArea(
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    const SizedBox(height: 4),
                    FadeSlideIn(child: _buildHeader()),
                    const SizedBox(height: 8),
                    FadeSlideIn(delay: 100, child: ReverseDark(child: CardStack(
                      cards: _mutableCards,
                      onAddCard: _openAddCard,
                      onEditCard: _openEditCard,
                      onBringToFront: _bringToFront,
                      onCardTap: _openCardDetail,
                      onCycleFrontToBack: _cycleFrontToBack,
                      onDragStateChanged: (v) => setState(() => _dragging = v),
                    ))),
                    const SizedBox(height: 12),
                    FadeSlideIn(delay: 180, child: AnimatedOpacity(
                      opacity: _dragging ? 0.0 : 1.0,
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeOutCubic,
                      child: IgnorePointer(
                        ignoring: _dragging,
                        child: QuickActions(
                      onSend: _openSend,
                      onRequest: _openRequest,
                      onTopUp: _openTopUp,
                      onMore: _openMore,
                    )))),
                    const SizedBox(height: 12),
                    FadeSlideIn(delay: 260, child: _buildExpensesHeader()),
                    const SizedBox(height: 10),
                    if (_txns.isNotEmpty)
                      Container(
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                              color: const Color(0x0F000000), width: 0.5),
                          boxShadow: AppColors.softShadow,
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(24),
                          child: Column(
                            children: [
                              for (final entry
                                  in _txns.take(5).toList().asMap().entries)
                                GroupedTxnRow(
                                  txn: entry.value,
                                  index: entry.key,
                                  isLast: entry.key ==
                                      (_txns.length < 5 ? _txns.length : 5) - 1,
                                  onDismissed: () => setState(() => _txns
                                      .removeWhere(
                                          (x) => x.id == entry.value.id)),
                                  onTap: () => _openTxnDetail(entry.value),
                                ),
                            ],
                          ),
                        ),
                      ),
                    const SizedBox(height: 80),
                  ]),
                ),
              ),
            ],
          ),
        )),
      ),
    ));
  }

  Widget _buildHeader() {
    final hour = DateTime.now().hour;
    final greeting = hour < 12
        ? 'Good morning'
        : (hour < 17 ? 'Good afternoon' : 'Good evening');
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 900),
      curve: const Cubic(0.32, 0.72, 0.0, 1.0),
      builder: (context, t, child) => Opacity(
        opacity: t.clamp(0.0, 1.0),
        child: Transform.translate(
          offset: Offset(0, (1 - t) * 12),
          child: child,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      greeting,
                      style: AppText.caption()
                          .copyWith(fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(width: 6),
                  ],
                ),
                const SizedBox(height: 4),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'VORTX',
                    style: AppText.titleLarge().copyWith(fontSize: 32, letterSpacing: -0.6),
                    maxLines: 1,
                  ),
                ),
                const SizedBox(height: 2),
                Text("Let's save your money.", style: AppText.caption()),
              ],
            ),
          ),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: _openMagpiePay,
            child: Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: AppColors.surface,
                shape: BoxShape.circle,
                boxShadow: AppColors.softShadow,
              ),
              child: const Icon(Icons.contactless_outlined,
                  size: 23, color: AppColors.textPrimary),
            ),
          ),
          const SizedBox(width: 10),
          Stack(
            children: [
              GestureDetector(
                onTap: () => NotificationsScreen.open(context),
                child: Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    shape: BoxShape.circle,
                    boxShadow: AppColors.softShadow,
                  ),
                  child: const Icon(Icons.notifications_none_rounded,
                      size: 23, color: AppColors.textPrimary),
                ),
              ),
              Positioned(
                right: 12,
                top: 11,
                child: Container(
                  width: 9,
                  height: 9,
                  decoration: BoxDecoration(
                    color: AppColors.badgeRed,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.surface, width: 1.5),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: _pickProfilePhoto,
            child: Container(
              width: 46,
              height: 46,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF48484A), Color(0xFF111111)],
                ),
                border: Border.all(color: AppColors.surface, width: 2),
                boxShadow: AppColors.purpleShadow,
              ),
              child: _profilePhotoPath == null
                  ? Center(child: Text('D', style: AppText.button()))
                  : Image.file(
                      File(_profilePhotoPath!),
                      fit: BoxFit.cover,
                      width: 46,
                      height: 46,
                      cacheWidth: 138,
                      errorBuilder: (_, __, ___) =>
                          Center(child: Text('D', style: AppText.button())),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExpensesHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text('Recent', style: AppText.titleSmall()),
        GestureDetector(
          onTap: _openAllTransactions,
          child: Text(
            'See all',
            style: AppText.caption(color: Color(0xFF0A60D6)).copyWith(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}
