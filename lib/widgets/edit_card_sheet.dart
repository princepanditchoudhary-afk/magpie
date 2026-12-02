import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/app_colors.dart';
import '../core/app_text.dart';
import '../models/wallet_models.dart';
import 'image_source_sheet.dart';
import 'press_scale.dart';
import 'user_avatar.dart';

class EditCardSheet extends StatefulWidget {
  final WalletCard card;
  final ValueChanged<WalletCard> onSave;
  final VoidCallback onDelete;
  final String? profilePhotoPath;
  final Future<String?> Function()? onPickProfile;

  const EditCardSheet({
    super.key,
    required this.card,
    required this.onSave,
    required this.onDelete,
    this.profilePhotoPath,
    this.onPickProfile,
  });

  @override
  State<EditCardSheet> createState() => _EditCardSheetState();
}

class _EditCardSheetState extends State<EditCardSheet> {
  late TextEditingController _holderCtrl;
  late TextEditingController _expiryCtrl;
  late TextEditingController _balanceCtrl;
  late int _colorIndex;
  String? _photoPath;
  String? _profilePath;

  @override
  void initState() {
    super.initState();
    _holderCtrl = TextEditingController(text: widget.card.holder);
    _expiryCtrl = TextEditingController(text: widget.card.expiry);
    _balanceCtrl = TextEditingController(
      text: widget.card.balance.toStringAsFixed(2),
    );
    _colorIndex = widget.card.colorIndex;
    _photoPath = widget.card.photoPath;
    _profilePath = widget.profilePhotoPath;
  }

  @override
  void dispose() {
    _holderCtrl.dispose();
    _expiryCtrl.dispose();
    _balanceCtrl.dispose();
    super.dispose();
  }

  bool get _isValid {
    final holderOk = _holderCtrl.text.trim().isNotEmpty;
    final expMatch = RegExp(r'^(\d{2})/(\d{2})$').firstMatch(_expiryCtrl.text);
    final month = expMatch != null ? (int.tryParse(expMatch.group(1)!) ?? 0) : 0;
    final expOk = expMatch != null && month >= 1 && month <= 12;
    final bal = double.tryParse(_balanceCtrl.text.trim());
    final balOk = bal != null && bal >= 0;
    return holderOk && expOk && balOk;
  }

  Future<void> _pickPhoto() async {
    final hasPhoto = _photoPath != null && _photoPath!.isNotEmpty;
    final picked = await showPickPhotoFlow(
      context,
      prefix: 'card_${widget.card.id}',
      hasExistingPhoto: hasPhoto,
      previousPhotoPath: _photoPath,
      onRemovePhoto: () {
        if (mounted) setState(() => _photoPath = null);
      },
    );
    if (picked != null && mounted) {
      setState(() => _photoPath = picked);
    }
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showCupertinoDialog<bool>(
      context: context,
      builder: (ctx) => CupertinoAlertDialog(
        title: const Text('Delete Card?'),
        content: Text(
          'Remove ${widget.card.brand} •••• ${widget.card.lastFour} from your wallet?',
        ),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      HapticFeedback.mediumImpact();
      widget.onDelete();
      Navigator.pop(context);
    }
  }

  void _save() {
    if (!_isValid) return;
    HapticFeedback.mediumImpact();
    final updated = widget.card.copyWith(
      holder: _holderCtrl.text.trim(),
      expiry: _expiryCtrl.text.trim(),
      balance: double.parse(_balanceCtrl.text.trim()),
      colorIndex: _colorIndex,
      photoPath: _photoPath,
      clearPhoto: _photoPath == null,
    );
    widget.onSave(updated);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final hasPhoto = _photoPath != null &&
        _photoPath!.isNotEmpty &&
        File(_photoPath!).existsSync();

    return Container(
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
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Edit Card', style: AppText.titleLarge()),
                    Text(
                      '${widget.card.brand} •••• ${widget.card.lastFour}',
                      style: AppText.caption(),
                    ),
                  ],
                ),
                PressScale(
                  onTap: _confirmDelete,
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: const BoxDecoration(
                      color: AppColors.badgeRedSoft,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.delete_outline_rounded,
                      color: AppColors.badgeRed,
                      size: 20,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),

            // Photo Background Picker Row
            PressScale(
              onTap: _pickPhoto,
              child: Container(
                height: 68,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  gradient: hasPhoto
                      ? null
                      : LinearGradient(
                          colors: AppColors.cardPalettes[_colorIndex],
                        ),
                  image: hasPhoto
                      ? DecorationImage(
                          image: FileImage(File(_photoPath!)),
                          fit: BoxFit.cover,
                          colorFilter: ColorFilter.mode(
                            Colors.black.withValues(alpha: 0.48),
                            BlendMode.darken,
                          ),
                        )
                      : null,
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.add_a_photo_rounded,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        hasPhoto ? 'Change Card Photo' : 'Add Photo Background',
                        style: AppText.bodyMedium(color: Colors.white),
                      ),
                    ),
                    if (hasPhoto)
                      GestureDetector(
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(() => _photoPath = null);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.55),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            'Remove',
                            style: AppText.caption(color: Colors.white)
                                .copyWith(fontSize: 11),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 18),
            Text(
              'Card Color',
              style: AppText.caption(color: AppColors.textSecondary)
                  .copyWith(fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(AppColors.cardPalettes.length, (i) {
                final selected = _colorIndex == i;
                return GestureDetector(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() => _colorIndex = i);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: AppColors.cardPalettes[i],
                      ),
                      border: selected
                          ? Border.all(color: AppColors.textPrimary, width: 2.5)
                          : null,
                    ),
                    child: selected
                        ? const Icon(
                            Icons.check_rounded,
                            color: Colors.white,
                            size: 18,
                          )
                        : null,
                  ),
                );
              }),
            ),

            const SizedBox(height: 18),
            _buildInput('Card Holder', _holderCtrl, TextInputType.name),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _buildInput(
                    'Expiry (MM/YY)',
                    _expiryCtrl,
                    TextInputType.number,
                    maxLength: 5,
                    formatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      const _EditExpiryFormatter(),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: _buildInput(
                    'Balance (\$)',
                    _balanceCtrl,
                    const TextInputType.numberWithOptions(decimal: true),
                    formatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),
            PressScale(
              onTap: _isValid ? _save : null,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                height: 54,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: _isValid ? AppColors.purple : AppColors.divider,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: _isValid ? AppColors.purpleShadow : const [],
                ),
                alignment: Alignment.center,
                child: Text(
                  'Save Changes',
                  style: AppText.button(
                    color: _isValid ? Colors.white : AppColors.textMuted,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInput(
    String label,
    TextEditingController controller,
    TextInputType type, {
    int? maxLength,
    List<TextInputFormatter>? formatters,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppText.caption(color: AppColors.textSecondary)
              .copyWith(fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.divider),
          ),
          child: TextField(
            controller: controller,
            keyboardType: type,
            maxLength: maxLength,
            inputFormatters: formatters,
            onChanged: (_) => setState(() {}),
            style: AppText.bodyMedium(),
            decoration: const InputDecoration(
              contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 13),
              border: InputBorder.none,
              counterText: '',
            ),
          ),
        ),
      ],
    );
  }
}

class _EditExpiryFormatter extends TextInputFormatter {
  const _EditExpiryFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    final clamped = digits.length > 4 ? digits.substring(0, 4) : digits;
    final buffer = StringBuffer();
    for (int i = 0; i < clamped.length; i++) {
      if (i == 2) buffer.write('/');
      buffer.write(clamped[i]);
    }
    final formatted = buffer.toString();
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
