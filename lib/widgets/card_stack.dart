import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/app_colors.dart';
import '../core/app_text.dart';

class WalletCard {
  final String id;
  final String brand;
  final String lastFour;
  final String holder;
  final String balance;
  final String expiry;
  final List<Color> gradient;

  const WalletCard({
    required this.id,
    required this.brand,
    required this.lastFour,
    required this.holder,
    required this.balance,
    required this.expiry,
    required this.gradient,
  });
}

class CardStack extends StatefulWidget {
  final List<WalletCard> cards;
  final VoidCallback onAddCard;

  const CardStack({super.key, required this.cards, required this.onAddCard});

  @override
  State<CardStack> createState() => _CardStackState();
}

class _CardStackState extends State<CardStack> {
  late int _frontIndex;

  @override
  void initState() {
    super.initState();
    _frontIndex = widget.cards.length - 1;
  }

  @override
  void didUpdateWidget(covariant CardStack old) {
    super.didUpdateWidget(old);
    if (widget.cards.length > old.cards.length) {
      setState(() => _frontIndex = widget.cards.length - 1);
    }
  }

  @override
  Widget build(BuildContext context) {
    final count = widget.cards.length;
    const double cardH = 220.0;
    const double peek = 42.0;
    final double totalH = cardH + (count - 1) * peek;

    // Build render order: back cards first, front card last
    final List<int> order = [
      for (int i = 0; i < count; i++)
        if (i != _frontIndex) i,
      _frontIndex,
    ];

    return SizedBox(
      height: totalH,
      child: Stack(
        clipBehavior: Clip.none,
        children: order.map((i) {
          final isFront = i == _frontIndex;
          final topPos = isFront ? (count - 1) * peek : i * peek;

          return AnimatedPositioned(
            duration: const Duration(milliseconds: 380),
            curve: Curves.easeOutCubic,
            left: 0,
            right: 0,
            top: topPos.toDouble(),
            child: GestureDetector(
              onTap: isFront
                  ? null
                  : () {
                      HapticFeedback.selectionClick();
                      setState(() => _frontIndex = i);
                    },
              child: AnimatedScale(
                scale: isFront ? 1.0 : 0.95,
                duration: const Duration(milliseconds: 300),
                child: _CardWidget(
                  card: widget.cards[i],
                  isFront: isFront,
                  onAddCard: widget.onAddCard,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _CardWidget extends StatelessWidget {
  final WalletCard card;
  final bool isFront;
  final VoidCallback onAddCard;

  const _CardWidget({required this.card, required this.isFront, required this.onAddCard});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 220,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: LinearGradient(
          colors: card.gradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: isFront ? AppColors.cardShadow : AppColors.softShadow,
      ),
      child: Stack(
        children: [
          // Glossy orb
          Positioned(
            right: -25,
            top: -40,
            child: Container(
              width: 160,
              height: 160,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [Color(0x28FFFFFF), Color(0x00FFFFFF)],
                ),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Top Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      _Chip(),
                      const SizedBox(width: 10),
                      Text('•••• ${card.lastFour}',
                          style: AppText.cardValue()),
                    ],
                  ),
                  _BrandBadge(brand: card.brand),
                ],
              ),
              // Balance (front only) or muted balance
              if (isFront)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('TOTAL BALANCE', style: AppText.cardLabel(color: Colors.white70)),
                    const SizedBox(height: 2),
                    Text(card.balance, style: AppText.cardBalance()),
                  ],
                )
              else
                Text(card.balance,
                    style: AppText.titleMedium(color: Colors.white.withValues(alpha: 0.75))),
              // Bottom Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  _InfoCol(label: 'CARD HOLDER', value: card.holder),
                  _InfoCol(label: 'EXPIRES', value: card.expiry),
                  if (isFront)
                    GestureDetector(
                      onTap: () {
                        HapticFeedback.lightImpact();
                        onAddCard();
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
                        decoration: BoxDecoration(
                          color: AppColors.buttonBlack,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(color: Colors.black.withValues(alpha: 0.3), blurRadius: 8, offset: const Offset(0, 3))
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.add_rounded, size: 15, color: Colors.white),
                            const SizedBox(width: 4),
                            Text('Add Card', style: AppText.caption(color: Colors.white).copyWith(fontWeight: FontWeight.w600)),
                          ],
                        ),
                      ),
                    )
                  else
                    const SizedBox(width: 24),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 32,
      height: 23,
      decoration: BoxDecoration(
        color: const Color(0xFFDFC274),
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: const Color(0xFFC09040), width: 0.8),
      ),
      child: Center(
        child: Container(
          width: 20,
          height: 12,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(3),
            border: Border.all(color: const Color(0xFF9A7020), width: 0.7),
          ),
        ),
      ),
    );
  }
}

class _BrandBadge extends StatelessWidget {
  final String brand;
  const _BrandBadge({required this.brand});

  @override
  Widget build(BuildContext context) {
    if (brand.toUpperCase() == 'MASTERCARD') {
      return SizedBox(
        width: 42,
        height: 26,
        child: Stack(
          children: [
            Positioned(
              left: 0, top: 3,
              child: Container(width: 22, height: 22, decoration: const BoxDecoration(color: Color(0xFFEB001B), shape: BoxShape.circle)),
            ),
            Positioned(
              right: 0, top: 3,
              child: Container(width: 22, height: 22, decoration: const BoxDecoration(color: Color(0xFFF79E1B), shape: BoxShape.circle)),
            ),
          ],
        ),
      );
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(4),
        color: Colors.white.withValues(alpha: 0.18),
      ),
      child: Text('VISA',
          style: AppText.cardValue().copyWith(
            fontStyle: FontStyle.italic,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.5,
            fontSize: 15,
          )),
    );
  }
}

class _InfoCol extends StatelessWidget {
  final String label;
  final String value;
  const _InfoCol({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppText.cardLabel(color: Colors.white60)),
        const SizedBox(height: 2),
        Text(value, style: AppText.cardValue()),
      ],
    );
  }
}
