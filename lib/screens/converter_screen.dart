import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/app_colors.dart';
import '../core/app_text.dart';

class ConverterScreen extends StatefulWidget {
  const ConverterScreen({super.key});
  @override
  State<ConverterScreen> createState() => _ConverterScreenState();
}

class _ConverterScreenState extends State<ConverterScreen> {
  static const String _key = 'inr_usd_rate';
  double _rate = 85.0;
  final _inr = TextEditingController();
  final _usd = TextEditingController();
  final _rateC = TextEditingController(text: '85.0');

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _inr.dispose();
    _usd.dispose();
    _rateC.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final p = await SharedPreferences.getInstance();
      final r = p.getDouble(_key);
      if (r != null && r > 0 && mounted) {
        setState(() {
          _rate = r;
          _rateC.text = r.toString();
        });
      }
    } catch (_) {}
  }

  double _num(String t) => double.tryParse(t.trim().replaceAll(',', '.')) ?? 0;

  void _fromInr(String t) {
    final a = _num(t);
    _usd.text = a > 0 ? (a / _rate).toStringAsFixed(2) : '';
  }

  void _fromUsd(String t) {
    final a = _num(t);
    _inr.text = a > 0 ? (a * _rate).toStringAsFixed(2) : '';
  }

  Future<void> _rateChanged(String t) async {
    final r = _num(t);
    if (r <= 0) return;
    _rate = r;
    _fromInr(_inr.text);
    try {
      final p = await SharedPreferences.getInstance();
      await p.setDouble(_key, r);
    } catch (_) {}
  }

  Widget _field(String label, String prefix, TextEditingController c,
      void Function(String) onChanged) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextField(
        controller: c,
        onChanged: onChanged,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
        style: AppText.titleSmall(),
        decoration: InputDecoration(
          labelText: label,
          prefixText: prefix,
          filled: true,
          fillColor: const Color(0xFFF2F2F7),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        title: Text('Converter', style: AppText.titleSmall()),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        children: [
          _field('Indian Rupees', '\u20b9 ', _inr, _fromInr),
          const Center(
              child: Icon(Icons.swap_vert_rounded,
                  size: 30, color: AppColors.textSecondary)),
          const SizedBox(height: 14),
          _field('US Dollars', '\$ ', _usd, _fromUsd),
          const SizedBox(height: 10),
          _field('1 USD = \u20b9 (rate)', '', _rateC, _rateChanged),
        ],
      ),
    );
  }
}
