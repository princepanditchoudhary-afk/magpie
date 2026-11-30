import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/app_colors.dart';
import '../core/app_text.dart';
import '../widgets/card_stack.dart';
import '../widgets/quick_actions.dart';
import '../widgets/expense_tile.dart';
import '../models/wallet_models.dart';
import '../widgets/add_card_sheet.dart';
import '../widgets/edit_card_sheet.dart';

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

  static const _expenses = [
    ExpenseItem(
      id: 'grocery_grocery_store',
      iconKey: 'grocery',
      title: 'Grocery Store',
      subtitle: 'Nov 29 · 10:14 AM',
      amount: 84.50,
      type: ExpenseType.expense,
    ),
    ExpenseItem(
      id: 'food_the_pasta_club',
      iconKey: 'food',
      title: 'The Pasta Club',
      subtitle: 'Nov 28 · 8:32 PM',
      amount: 36.00,
      type: ExpenseType.expense,
    ),
    ExpenseItem(
      id: 'transport_uber_ride',
      iconKey: 'transport',
      title: 'Uber Ride',
      subtitle: 'Nov 28 · 6:15 PM',
      amount: 14.20,
      type: ExpenseType.expense,
    ),
    ExpenseItem(
      id: 'income_salary_credit',
      iconKey: 'income',
      title: 'Salary Credit',
      subtitle: 'Nov 27 · 9:00 AM',
      amount: 5200.00,
      type: ExpenseType.income,
    ),
    ExpenseItem(
      id: 'media_netflix__monthly',
      iconKey: 'media',
      title: 'Netflix · Monthly',
      subtitle: 'Nov 26 · 12:00 AM',
      amount: 15.99,
      type: ExpenseType.expense,
    ),
  ];

  late List<WalletCard> _mutableCards;

  @override
  void initState() {
    super.initState();
    _mutableCards = List.from(_cards);
  }

  void _openAddCard() {
    HapticFeedback.lightImpact();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AddCardSheet(
        onCardAdded: (data) {
          setState(() {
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
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => EditCardSheet(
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
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 22),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    const SizedBox(height: 20),
                    _buildHeader(),
                    const SizedBox(height: 28),
                    CardStack(
                      cards: _mutableCards,
                      onAddCard: _openAddCard,
                      onEditCard: _openEditCard,
                      onBringToFront: _bringToFront,
                      onCycleFrontToBack: _cycleFrontToBack,
                    ),
                    const SizedBox(height: 32),
                    QuickActions(
                      onSend: () => HapticFeedback.selectionClick(),
                      onRequest: () => HapticFeedback.selectionClick(),
                      onTopUp: () => HapticFeedback.selectionClick(),
                      onMore: () => HapticFeedback.selectionClick(),
                    ),
                    const SizedBox(height: 32),
                    _buildExpensesHeader(),
                    const SizedBox(height: 14),
                    ..._expenses.asMap().entries.map((entry) {
                      final index = entry.key;
                      final expense = entry.value;
                      return ExpenseTile(
                        expense: expense,
                        index: index,
                        onDismissed: () {},
                        onTap: () => HapticFeedback.selectionClick(),
                      );
                    }),
                    const SizedBox(height: 32),
                  ]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Hello DailyFlutterUI 👋', style: AppText.caption()),
              const SizedBox(height: 2),
              Text("Let's save your money.", style: AppText.titleLarge()),
            ],
          ),
        ),
        const SizedBox(width: 12),
        // Bell icon with red dot
        Stack(
          children: [
            GestureDetector(
              onTap: () => HapticFeedback.selectionClick(),
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  shape: BoxShape.circle,
                  boxShadow: AppColors.softShadow,
                ),
                child: const Icon(Icons.notifications_outlined, size: 22, color: AppColors.textPrimary),
              ),
            ),
            Positioned(
              right: 10,
              top: 10,
              child: Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: AppColors.badgeRed,
                  shape: BoxShape.circle,
                  boxShadow: [BoxShadow(color: Color(0x50FF3B30), blurRadius: 4)],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(width: 10),
        // Avatar
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.purple,
            shape: BoxShape.circle,
            boxShadow: AppColors.softShadow,
          ),
          child: const Center(
            child: Text('D', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 18)),
          ),
        ),
      ],
    );
  }

  Widget _buildExpensesHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text('Manage Expenses', style: AppText.titleSmall()),
        GestureDetector(
          onTap: () => HapticFeedback.selectionClick(),
          child: Text(
            'View All',
            style: AppText.caption(color: AppColors.purple).copyWith(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}
