import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/app_colors.dart';
import '../core/app_text.dart';
import '../models/wallet_models.dart';
import 'press_scale.dart';
import 'user_avatar.dart';

class _SpringOutCurve extends Curve {
  const _SpringOutCurve();

  @override
  double transformInternal(double t) {
    // Smooth critically-damped-feel spring overshoot curve (~450ms)
    return Curves.easeOutBack.transformInternal(t).clamp(0.0, 1.04);
  }
}

class CardStack extends StatefulWidget {
  final List<WalletCard> cards;
  final VoidCallback onAddCard;
  final ValueChanged<WalletCard> onEditCard;
  final ValueChanged<WalletCard> onBringToFront;
  final ValueChanged<WalletCard>? onCardTap;
  final VoidCallback onCycleFrontToBack;
  final bool hapticsEnabled;
  final ValueChanged<bool>? onDragStateChanged;

  const CardStack({
    super.key,
    required this.cards,
    required this.onAddCard,
    required this.onEditCard,
    required this.onBringToFront,
    this.onCardTap,
    required this.onCycleFrontToBack,
    this.hapticsEnabled = true,
    this.onDragStateChanged,
  });

  @override
  State<CardStack> createState() => _CardStackState();
}

class _CardStackState extends State<CardStack> {
  double _dragY = 0;
  bool _isDragging = false;

  void _notifyDragEnd() {
    Future<void>.delayed(const Duration(milliseconds: 320), () {
      if (!mounted || _isDragging) return;
      widget.onDragStateChanged?.call(false);
    });
  }

  void _onDragCancel() {
    if (!_isDragging) return;
    setState(() {
      _isDragging = false;
      _dragY = 0;
    });
    _notifyDragEnd();
  }

  void _onDragStart(DragStartDetails _) {
    if (widget.cards.length < 2) return;
    setState(() => _isDragging = true);
    widget.onDragStateChanged?.call(true);
  }

  void _onDragUpdate(DragUpdateDetails details) {
    if (widget.cards.length < 2) return;
    setState(() {
      final next = _dragY + details.delta.dy;
      _dragY = next.clamp(-18.0, 150.0);
    });
  }

  void _onDragEnd(DragEndDetails details) {
    if (widget.cards.length < 2) {
      setState(() {
        _isDragging = false;
        _dragY = 0;
      });
      return;
    }

    final velocity = details.primaryVelocity ?? 0;
    final shouldCycle = _dragY > 54 || velocity > 360;

    setState(() {
      _isDragging = false;
      _dragY = 0;
    });

    _notifyDragEnd();
    if (shouldCycle) {
      if (widget.hapticsEnabled) HapticFeedback.mediumImpact();
      widget.onCycleFrontToBack();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.cards.isEmpty) {
      return _EmptyWalletCard(onAddCard: widget.onAddCard);
    }

    final count = widget.cards.length;
    const double cardH = 196.0;
    const double peek = 36.0;
    final double totalH = cardH + (count - 1) * peek;

    // Cards are ordered from back (0) to front (count - 1)
    return SizedBox(
      height: totalH,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          for (int i = 0; i < count; i++)
            _buildPositionedCard(
              card: widget.cards[i],
              index: i,
              count: count,
              peek: peek,
              cardH: cardH,
            ),
        ],
      ),
    );
  }

  Widget _buildPositionedCard({
    required WalletCard card,
    required int index,
    required int count,
    required double peek,
    required double cardH,
  }) {
    final isFront = index == count - 1;
    final depthFromFront = (count - 1) - index;
    final dragFactor = (_dragY / 140.0).clamp(0.0, 1.0);

    // Base top offset; back cards nudge down slightly while user pulls front card down
    final double baseTop = index * peek;
    final double topPos = isFront
        ? baseTop + _dragY
        : baseTop + (dragFactor * (peek * 0.35));

    // Scale gently shrinks for deeper back cards and while dragging front card
    final double baseScale = (1.0 - depthFromFront * 0.04).clamp(0.84, 1.0);
    final double scale = isFront
        ? (1.0 - dragFactor * 0.045)
        : (baseScale + dragFactor * 0.025).clamp(0.84, 1.0);

    return AnimatedPositioned(
      key: ValueKey(card.id),
      duration: _isDragging
          ? Duration.zero
          : const Duration(milliseconds: 450),
      curve: const _SpringOutCurve(),
      left: 0,
      right: 0,
      top: topPos,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: isFront
            ? (widget.onCardTap == null
                ? null
                : () {
                    if (widget.hapticsEnabled) HapticFeedback.selectionClick();
                    widget.onCardTap!(card);
                  })
            : () {
                if (widget.hapticsEnabled) HapticFeedback.selectionClick();
                widget.onBringToFront(card);
              },
        onLongPress: () {
          if (widget.hapticsEnabled) HapticFeedback.mediumImpact();
          widget.onEditCard(card);
        },
        onVerticalDragStart: isFront ? _onDragStart : null,
        onVerticalDragUpdate: isFront ? _onDragUpdate : null,
        onVerticalDragEnd: isFront ? _onDragEnd : null,
        onVerticalDragCancel: isFront ? _onDragCancel : null,
        child: AnimatedScale(
          scale: scale,
          duration: _isDragging
              ? Duration.zero
              : const Duration(milliseconds: 450),
          curve: const _SpringOutCurve(),
          child: _CardWidget(
            card: card,
            cardHeight: cardH,
            isFront: isFront,
            onAddCard: widget.onAddCard,
            onEditCard: () => widget.onEditCard(card),
          ),
        ),
      ),
    );
  }
}

class _CardWidget extends StatelessWidget {
  final WalletCard card;
  final double cardHeight;
  final bool isFront;
  final VoidCallback onAddCard;
  final VoidCallback onEditCard;

  const _CardWidget({
    required this.card,
    required this.cardHeight,
    required this.isFront,
    required this.onAddCard,
    required this.onEditCard,
  });

  @override
  Widget build(BuildContext context) {
    final hasPhoto = card.photoPath != null &&
        card.photoPath!.isNotEmpty &&
        File(card.photoPath!).existsSync();

    return AnimatedContainer(
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOutCubic,
      height: cardHeight,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: hasPhoto
            ? null
            : LinearGradient(
                colors: card.gradient,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
        boxShadow: isFront ? AppColors.cardShadow : AppColors.backCardShadow,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(26),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (hasPhoto) ...[
              Image.file(
                File(card.photoPath!),
                fit: BoxFit.cover,
                cacheWidth: 1080,
              ),
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.42),
                      Colors.black.withValues(alpha: 0.72),
                    ],
                  ),
                ),
              ),
            ] else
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
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Top row
                  Row(
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            const _Chip(),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                '•••• ${card.lastFour}',
                                style: AppText.cardValue(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (isFront) ...[
                        PressScale(
                          onTap: onEditCard,
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.16),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.edit_outlined,
                              size: 15,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                      ],
                      CardBrandBadge(brand: card.brand),
                    ],
                  ),

                  // Balance row
                  if (isFront)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'TOTAL BALANCE',
                          style: AppText.cardLabel(color: Colors.white70),
                        ),
                        const SizedBox(height: 2),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: _AnimatedBalanceText(balance: card.balance),
                        ),
                      ],
                    )
                  else
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        formatCurrency(card.balance),
                        style: AppText.titleMedium(
                          color: Colors.white.withValues(alpha: 0.8),
                        ),
                      ),
                    ),

                  // Bottom row — overflow-safe with Expanded/Flexible
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        flex: 3,
                        child: _InfoCol(
                          label: 'CARD HOLDER',
                          value: card.holder,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        flex: 2,
                        child: _InfoCol(
                          label: 'EXPIRES',
                          value: card.expiry,
                        ),
                      ),
                      if (isFront) ...[
                        const SizedBox(width: 8),
                        Flexible(
                          flex: 0,
                          child: PressScale(
                            onTap: onAddCard,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.buttonBlack,
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.3),
                                    blurRadius: 8,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.add_rounded,
                                    size: 15,
                                    color: Colors.white,
                                  ),
                                  const SizedBox(width: 3),
                                  Text(
                                    'Add Card',
                                    style: AppText.caption(color: Colors.white)
                                        .copyWith(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AnimatedBalanceText extends StatelessWidget {
  final double balance;
  const _AnimatedBalanceText({required this.balance});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: balance),
      duration: const Duration(milliseconds: 1400),
      curve: const Cubic(0.32, 0.72, 0.0, 1.0),
      builder: (context, value, _) {
        return Text(
          formatCurrency(value),
          style: AppText.cardBalance(),
        );
      },
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 30,
      height: 22,
      decoration: BoxDecoration(
        color: const Color(0xFFDFC274),
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: const Color(0xFFC09040), width: 0.8),
      ),
      child: Center(
        child: Container(
          width: 18,
          height: 11,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(3),
            border: Border.all(color: const Color(0xFF9A7020), width: 0.7),
          ),
        ),
      ),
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
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: AppText.cardLabel(color: Colors.white60),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: AppText.cardValue(),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

class _EmptyWalletCard extends StatelessWidget {
  final VoidCallback onAddCard;
  const _EmptyWalletCard({required this.onAddCard});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 204,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(26),
        boxShadow: AppColors.softShadow,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: const BoxDecoration(
              color: AppColors.purpleSoft,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.credit_card_outlined,
              color: AppColors.purple,
              size: 26,
            ),
          ),
          const SizedBox(height: 12),
          Text('No cards in your wallet', style: AppText.titleSmall()),
          const SizedBox(height: 4),
          Text(
            'Add a card to get started.',
            style: AppText.caption(),
          ),
          const SizedBox(height: 14),
          PressScale(
            onTap: onAddCard,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.purple,
                borderRadius: BorderRadius.circular(20),
                boxShadow: AppColors.purpleShadow,
              ),
              child: Text('+ Add Card', style: AppText.button()),
            ),
          ),
        ],
      ),
    );
  }
}
