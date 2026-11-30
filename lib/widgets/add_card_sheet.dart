import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/app_colors.dart';
import '../core/app_text.dart';

class AddCardSheet extends StatefulWidget {
  final void Function(Map<String, String> cardData) onCardAdded;

  const AddCardSheet({super.key, required this.onCardAdded});

  @override
  State<AddCardSheet> createState() => _AddCardSheetState();
}

class _AddCardSheetState extends State<AddCardSheet> {
  final _formKey = GlobalKey<FormState>();
  final _numberCtrl = TextEditingController();
  final _expiryCtrl = TextEditingController();
  final _cvvCtrl = TextEditingController();

  bool get _isValid =>
      _rawNumber.length == 16 &&
      _expiryCtrl.text.length == 5 &&
      _cvvCtrl.text.length == 3;

  String get _rawNumber => _numberCtrl.text.replaceAll(' ', '');

  @override
  void dispose() {
    _numberCtrl.dispose();
    _expiryCtrl.dispose();
    _cvvCtrl.dispose();
    super.dispose();
  }

  void _onAdd() {
    if (!_isValid) return;
    HapticFeedback.mediumImpact();
    widget.onCardAdded({
      'number': _rawNumber,
      'expiry': _expiryCtrl.text,
      'cvv': _cvvCtrl.text,
    });
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 32,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Drag Handle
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
          const SizedBox(height: 24),
          Text('Add Card', style: AppText.titleLarge()),
          const SizedBox(height: 4),
          Text('Enter your card details.', style: AppText.body(color: AppColors.textSecondary)),
          const SizedBox(height: 28),

          // Card Number Field
          _FieldLabel(label: 'Card Number'),
          const SizedBox(height: 8),
          _buildNumberField(),

          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _FieldLabel(label: 'Expiry (MM/YY)'),
                    const SizedBox(height: 8),
                    _buildExpiryField(),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _FieldLabel(label: 'CVV'),
                    const SizedBox(height: 8),
                    _buildCvvField(),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),

          // Add Card Button
          StatefulBuilder(
            builder: (context, setBtn) {
              return AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: double.infinity,
                child: GestureDetector(
                  onTap: _isValid ? _onAdd : null,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    height: 54,
                    decoration: BoxDecoration(
                      color: _isValid ? AppColors.purple : AppColors.divider,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: _isValid ? AppColors.purpleShadow : [],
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
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildNumberField() {
    return _StyledField(
      controller: _numberCtrl,
      hint: '0000  0000  0000  0000',
      keyboardType: TextInputType.number,
      maxLength: 19, // 16 digits + 3 spaces
      suffix: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: AppColors.purpleSoft,
          borderRadius: BorderRadius.circular(5),
        ),
        child: Text(
          'VISA',
          style: AppText.caption(color: AppColors.purple).copyWith(
            fontStyle: FontStyle.italic,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        _CardNumberFormatter(),
      ],
      onChanged: (_) => setState(() {}),
    );
  }

  Widget _buildExpiryField() {
    return _StyledField(
      controller: _expiryCtrl,
      hint: 'MM/YY',
      keyboardType: TextInputType.number,
      maxLength: 5,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        _ExpiryFormatter(),
      ],
      onChanged: (_) => setState(() {}),
    );
  }

  Widget _buildCvvField() {
    return _StyledField(
      controller: _cvvCtrl,
      hint: '000',
      keyboardType: TextInputType.number,
      maxLength: 3,
      obscureText: true,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      onChanged: (_) => setState(() {}),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String label;
  const _FieldLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    return Text(label, style: AppText.caption(color: AppColors.textSecondary).copyWith(fontWeight: FontWeight.w500));
  }
}

class _StyledField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final TextInputType keyboardType;
  final int maxLength;
  final bool obscureText;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String>? onChanged;
  final Widget? suffix;

  const _StyledField({
    required this.controller,
    required this.hint,
    required this.keyboardType,
    required this.maxLength,
    this.obscureText = false,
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
        border: Border.all(color: AppColors.divider, width: 1),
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
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          border: InputBorder.none,
          counterText: '',
          suffixIcon: suffix != null ? Padding(padding: const EdgeInsets.only(right: 12), child: suffix) : null,
          suffixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
        ),
      ),
    );
  }
}

class _CardNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue old, TextEditingValue newVal) {
    final digits = newVal.text.replaceAll(' ', '');
    final buffer = StringBuffer();
    for (int i = 0; i < digits.length && i < 16; i++) {
      if (i > 0 && i % 4 == 0) buffer.write('  ');
      buffer.write(digits[i]);
    }
    final str = buffer.toString();
    return newVal.copyWith(
      text: str,
      selection: TextSelection.collapsed(offset: str.length),
    );
  }
}

class _ExpiryFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue old, TextEditingValue newVal) {
    final digits = newVal.text.replaceAll('/', '');
    final buffer = StringBuffer();
    for (int i = 0; i < digits.length && i < 4; i++) {
      if (i == 2) buffer.write('/');
      buffer.write(digits[i]);
    }
    final str = buffer.toString();
    return newVal.copyWith(
      text: str,
      selection: TextSelection.collapsed(offset: str.length),
    );
  }
}
