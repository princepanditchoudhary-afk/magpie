import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/app_colors.dart';
import '../core/app_text.dart';
import '../widgets/card_stack.dart';
import '../widgets/quick_actions.dart';
import '../widgets/expense_tile.dart';
import '../widgets/add_card_sheet.dart';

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
      balance: '\$12,440.00',
      expiry: '03/27',
      gradient: [Color(0xFF1F7A6B), Color(0xFF0F4E44)],
    ),
    WalletCard(
      id: 'c2',
      brand: 'MASTERCARD',
      lastFour: '2585',
      holder: 'dailyflutterui',
      balance: '\$8,350.50',
      expiry: '11/25',
      gradient: [Color(0xFFC77A1F), Color(0xFF8F5412)],
    ),
    WalletCard(
      id: 'c3',
      brand: 'VISA',
      lastFour: '7845',
      holder: 'dailyflutterui',
      balance: '\$56,782.80',
      expiry: '08/26',
      gradient: [Color(0xFF5B3FD9), Color(0xFF3B25A0)],
    ),
  ];

  static const _expenses = [
    ExpenseCategory(
      icon: Icons.local_grocery_store_rounded,
      color: Color(0xFF5B3FD9),
      bgColor: Color(0xFFEFEBFF),
      title: 'Grocery Store',
      subtitle: 'Nov 29 · 10:14 AM',
      amount: '\$84.50',
      isDebit: true,
    ),
    ExpenseCategory(
      icon: Icons.restaurant_rounded,
      color: Color(0xFFC77A1F),
      bgColor: Color(0xFFFFF4E5),
      title: 'The Pasta Club',
      subtitle: 'Nov 28 · 8:32 PM',
      amount: '\$36.00',
      isDebit: true,
    ),
    ExpenseCategory(
      icon: Icons.local_taxi_rounded,
      color: Color(0xFF1F7A6B),
      bgColor: Color(0xFFE5F5F3),
      title: 'Uber Ride',
      subtitle: 'Nov 28 · 6:15 PM',
      amount: '\$14.20',
      isDebit: true,
    ),
    ExpenseCategory(
      icon: Icons.arrow_downward_rounded,
      color: Color(0xFF34C759),
      bgColor: Color(0xFFE8F9ED),
      title: 'Salary Credit',
      subtitle: 'Nov 27 · 9:00 AM',
      amount: '\$5,200.00',
      isDebit: false,
    ),
    ExpenseCategory(
      icon: Icons.movie_filter_rounded,
      color: Color(0xFFFF3B30),
      bgColor: Color(0xFFFFECEB),
      title: 'Netflix · Monthly',
      subtitle: 'Nov 26 · 12:00 AM',
      amount: '\$15.99',
      isDebit: true,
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
              id: 'c${_mutableCards.length + 1}',
              brand: 'VISA',
              lastFour: data['number']!.substring(data['number']!.length - 4),
              holder: 'dailyflutterui',
              balance: '\$0.00',
              expiry: data['expiry']!,
              gradient: const [Color(0xFF2D2D7E), Color(0xFF1A1A5C)],
            ));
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
                    CardStack(cards: _mutableCards, onAddCard: _openAddCard),
                    const SizedBox(height: 32),
                    const QuickActions(),
                    const SizedBox(height: 32),
                    _buildExpensesHeader(),
                    const SizedBox(height: 14),
                    ..._expenses.map((e) => ExpenseTile(expense: e)),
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
