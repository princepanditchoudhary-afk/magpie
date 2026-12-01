import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/app_colors.dart';
import '../core/app_text.dart';
import '../models/wallet_models.dart';
import 'press_scale.dart';
import 'user_avatar.dart';

class NewCardPayload {
  final String brand;
  final String lastFour;
  final String holder;
  final String expiry;

  const NewCardPayload({
    required this.brand,
    required this.lastFour,
    required this.holder,
    required this.expiry,
  });
}

class AddCardSheet extends StatefulWidget {
  final void Function(NewCardPayload cardData) onCardAdded;
  final String defaultHolder;

  const AddCardSheet({
    super.key,
    required this.onCardAdded,
    this.defaultHolder = 'dailyflutterui',
  });

  @override
  State<AddCardSheet> createState() => _AddCardSheetState();
}

class _AddCardSheetState extends State<AddCardSheet> {
  final _holderCtrl = TextEditingController();
  final _numberCtrl = TextEditingController();
  final _expiryCtrl = TextEditingController();
  final _cvvCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _holderCtrl.text = widget.defaultHolder;
  }

  String get _digits => _numberCtrl.text.replaceAll(RegExp(r'\D'), '');

  CardBrand get _detectedBrand => detectCardBrand(_digits);

  CardBrandSpec get _brandSpec => kBrandSpecs[_detectedBrand]!;

  bool get _hasValidNumber => _detectedBrand == CardBrand.unknown ? (_digits.length >= 13 && _digits.length <= 19) : _digits.length == _brandSpec.cardLength;

  bool get _hasValidExpiry => isValidExpiry(_expiryCtrl.text);

  bool get _hasValidCvv => _cvvCtrl.text.length >= 3 && _cvvCtrl.text.length <= _brandSpec.cvvLength;

  bool get _hasValidHolder => _holderCtrl.text.trim().isNotEmpty;

  bool get _isValid =>
      _hasValidNumber && _hasValidExpiry && _hasValidCvv && _hasValidHolder;

  @override
  void dispose() {
    _holderCtrl.clear();
    _numberCtrl.clear();
    _expiryCtrl.clear();
    _cvvCtrl.clear();
    _holderCtrl.dispose();
    _numberCtrl.dispose();
    _expiryCtrl.dispose();
    _cvvCtrl.dispose();
    super.dispose();
  }

  void _onAdd() {
    if (!_isValid) return;
    HapticFeedback.mediumImpact();
    final digits = _digits;
    final lastFour = digits.substring(digits.length - 4);
    final payload = NewCardPayload(
      brand: _brandSpec.label,
      lastFour: lastFour,
      holder: _holderCtrl.text.trim(),
      expiry: _expiryCtrl.text.trim(),
    );
    // Clear sensitive inputs immediately and never persist full number or CVV
    _numberCtrl.clear();
    _cvvCtrl.clear();
    widget.onCardAdded(payload);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final spec = _brandSpec;
    final expiryText = _expiryCtrl.text;
    final showExpiryPastError = expiryText.length == 5 && !_hasValidExpiry;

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
            const SizedBox(height: 22),
            Text('Add Card', style: AppText.titleLarge()),
            const SizedBox(height: 4),
            Text(
              'Enter your card details. Only brand & last 4 digits are saved.',
              style: AppText.caption(),
            ),
            const SizedBox(height: 22),

            const _FieldLabel(label: 'Cardholder Name'),
            const SizedBox(height: 8),
            _StyledField(
              controller: _holderCtrl,
              hint: 'e.g. Alex Rivera',
              keyboardType: TextInputType.name,
              maxLength: 32,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 16),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const _FieldLabel(label: 'Card Number'),
                Text(
                  '${_digits.length}/${spec.cardLength}',
                  style: AppText.caption(
                    color: _hasValidNumber
                        ? AppColors.incomeGreen
                        : AppColors.textSecondary,
                  ).copyWith(fontSize: 12),
                ),
              ],
            ),
            const SizedBox(height: 8),
            _StyledField(
              controller: _numberCtrl,
              hint: spec.numberHint,
              keyboardType: TextInputType.number,
              maxLength: spec.cardLength + spec.groups.length - 1,
              suffix: CardBrandBadge(brand: spec.label, darkStyle: true),
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                const _DynamicCardNumberFormatter(),
              ],
              onChanged: (_) {
                // Trim CVV if switching from 4-digit Amex to 3-digit brand
                if (_cvvCtrl.text.length > _brandSpec.cvvLength) {
                  _cvvCtrl.text =
                      _cvvCtrl.text.substring(0, _brandSpec.cvvLength);
                }
                setState(() {});
              },
            ),

            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _FieldLabel(label: 'Expiry (MM/YY)'),
                      const SizedBox(height: 8),
                      _StyledField(
                        controller: _expiryCtrl,
                        hint: 'MM/YY',
                        keyboardType: TextInputType.number,
                        maxLength: 5,
                        hasError: showExpiryPastError,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          const _ExpiryFormatter(),
                        ],
                        onChanged: (_) => setState(() {}),
                      ),
                      if (showExpiryPastError) ...[
                        const SizedBox(height: 4),
                        Text(
                          'Invalid or expired',
                          style: AppText.caption(color: AppColors.badgeRed)
                              .copyWith(fontSize: 11),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _FieldLabel(label: 'CVV (${spec.cvvLength == 4 ? '3-4' : '3'} digits)'),
                      const SizedBox(height: 8),
                      _StyledField(
                        controller: _cvvCtrl,
                        hint: spec.cvvHint,
                        keyboardType: TextInputType.number,
                        maxLength: spec.cvvLength,
                        obscureText: true,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        onChanged: (_) => setState(() {}),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),

            PressScale(
              onTap: _isValid ? _onAdd : null,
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
                  'Add Card',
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
}

class _FieldLabel extends StatelessWidget {
  final String label;
  const _FieldLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: AppText.caption(color: AppColors.textSecondary)
          .copyWith(fontWeight: FontWeight.w500),
    );
  }
}

class _StyledField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final TextInputType keyboardType;
  final int maxLength;
  final bool obscureText;
  final bool hasError;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String>? onChanged;
  final Widget? suffix;

  const _StyledField({
    required this.controller,
    required this.hint,
    required this.keyboardType,
    required this.maxLength,
    this.obscureText = false,
    this.hasError = false,
    this.inputFormatters,
    this.onChanged,
    this.suffix,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: hasError ? AppColors.badgeRed : AppColors.divider,
          width: 1,
        ),
      ),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        maxLength: maxLength,
        obscureText: obscureText,
        inputFormatters: inputFormatters,
        onChanged: onChanged,
        style: AppText.bodyMedium(),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: AppText.bodyMedium(color: AppColors.textMuted),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          border: InputBorder.none,
          counterText: '',
          suffixIcon: suffix != null
              ? Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: suffix,
                )
              : null,
          suffixIconConstraints:
              const BoxConstraints(minWidth: 0, minHeight: 0),
        ),
      ),
    );
  }
}

class _DynamicCardNumberFormatter extends TextInputFormatter {
  const _DynamicCardNumberFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    final brand = detectCardBrand(digits);
    final spec = kBrandSpecs[brand]!;
    final clamped = digits.length > spec.cardLength
        ? digits.substring(0, spec.cardLength)
        : digits;

    final buffer = StringBuffer();
    int offset = 0;
    for (int g = 0; g < spec.groups.length; g++) {
      final groupSize = spec.groups[g];
      if (offset >= clamped.length) break;
      if (g > 0) buffer.write(' ');
      final end = (offset + groupSize).clamp(0, clamped.length);
      buffer.write(clamped.substring(offset, end));
      offset = end;
    }

    final formatted = buffer.toString();
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

class _ExpiryFormatter extends TextInputFormatter {
  const _ExpiryFormatter();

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
