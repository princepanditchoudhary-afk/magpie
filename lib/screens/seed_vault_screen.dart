import '../widgets/fade_route.dart';
import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/app_colors.dart';
import '../core/app_lock.dart';
import '../core/app_text.dart';
import '../core/seed_vault.dart';
import '../widgets/app_lock_ui.dart';
import '../widgets/press_scale.dart';

Timer? _clipTimer;

Future<void> _copyAndAutoClear(String text) async {
  await Clipboard.setData(ClipboardData(text: text));
  HapticFeedback.selectionClick();
  _clipTimer?.cancel();
  _clipTimer = Timer(const Duration(seconds: 30), () async {
    try {
      final cur = await Clipboard.getData(Clipboard.kTextPlain);
      final t = cur?.text;
      if (t == null || t.isEmpty || t == text) {
        await Clipboard.setData(const ClipboardData(text: ''));
      }
    } catch (_) {}
  });
}

Widget _pill(String text, IconData icon, VoidCallback onTap,
    {bool danger = false}) {
  final Color fg = danger ? const Color(0xFFE53935) : AppColors.purple;
  final Color bg = danger ? const Color(0x1FE53935) : AppColors.purpleSoft;
  return PressScale(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 17, color: fg),
          const SizedBox(width: 6),
          Text(
            text,
            style: TextStyle(
              color: fg,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ],
      ),
    ),
  );
}

Widget _card(String label, Widget body) {
  return Container(
    width: double.infinity,
    margin: const EdgeInsets.only(top: 14),
    padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppText.caption()),
        const SizedBox(height: 8),
        body,
      ],
    ),
  );
}

Widget _banner() {
  return Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: AppColors.purpleSoft,
      borderRadius: BorderRadius.circular(18),
    ),
    child: Row(
      children: [
        Icon(Icons.lock_rounded, color: AppColors.purple, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            'Saved encrypted on this phone only. Keep another safe copy too, because it is lost if the app is uninstalled.',
            style: AppText.caption(),
          ),
        ),
      ],
    ),
  );
}

String _mask(String s) {
  if (s.isEmpty) return 'Not saved';
  final words = s.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;
  if (words > 1) return List.filled(words, '••••').join('  ');
  return '•' * (s.length > 20 ? 20 : s.length);
}

Widget _viewCard(String label, String value, bool shown, bool copied,
    VoidCallback toggle, VoidCallback copy) {
  return _card(
    label,
    Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          shown ? (value.isEmpty ? 'Not saved' : value) : _mask(value),
          style: const TextStyle(fontSize: 15, height: 1.4),
        ),
        if (value.isNotEmpty) ...[
          const SizedBox(height: 12),
          Row(
            children: [
              _pill(
                shown ? 'Hide' : 'Show',
                shown
                    ? Icons.visibility_off_rounded
                    : Icons.visibility_rounded,
                toggle,
              ),
              const SizedBox(width: 10),
              _pill(
                copied ? 'Copied' : 'Copy',
                copied ? Icons.check_rounded : Icons.copy_rounded,
                copy,
              ),
            ],
          ),
        ],
      ],
    ),
  );
}

class SeedVaultScreen extends StatefulWidget {
  const SeedVaultScreen({super.key});

  static Future<void> open(BuildContext context) async {
    if (!AppLock.enabled.value) {
      final go = await showCupertinoDialog<bool>(
        context: context,
        builder: (ctx) => CupertinoAlertDialog(
          title: const Text('Set an app PIN first'),
          content: const Text(
              'Seed Vault stays locked behind your PIN. Create one to continue.'),
          actions: [
            CupertinoDialogAction(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancel'),
            ),
            CupertinoDialogAction(
              isDefaultAction: true,
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('Set PIN'),
            ),
          ],
        ),
      );
      if (go != true || !context.mounted) return;
      final made = await PinSetupScreen.open(context);
      if (!made || !context.mounted) return;
    } else {
      final ok = await PinVerifyScreen.open(context, title: 'Enter PIN');
      if (!ok || !context.mounted) return;
    }
    await Navigator.of(context).push<void>(
      FadePageRoute<void>(builder: (_) => const SeedVaultScreen()),
    );
  }

  @override
  State<SeedVaultScreen> createState() => _SeedVaultScreenState();
}

class _SeedVaultScreenState extends State<SeedVaultScreen> {
  List<VaultWallet> _wallets = <VaultWallet>[];
  bool _loading = true;
  bool _loadFailed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final data = await SeedVault.load();
    if (!mounted) return;
    setState(() {
      _loading = false;
      if (data == null) {
        _loadFailed = true;
      } else {
        _wallets = data;
      }
    });
  }

  Future<bool> _persist(List<VaultWallet> next) async {
    final ok = await SeedVault.save(next);
    if (ok && mounted) setState(() => _wallets = next);
    return ok;
  }

  Future<bool> _upsert(VaultWallet w) {
    final next = List<VaultWallet>.of(_wallets);
    final i = next.indexWhere((e) => e.id == w.id);
    if (i >= 0) {
      next[i] = w;
    } else {
      next.add(w);
    }
    return _persist(next);
  }

  Future<bool> _remove(String id) {
    final next = _wallets.where((e) => e.id != id).toList();
    return _persist(next);
  }

  Future<void> _openWallet(VaultWallet? w) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => _WalletScreen(
          wallet: w,
          onSave: _upsert,
          onDelete: _remove,
        ),
      ),
    );
  }

  Widget _tile(VaultWallet w) {
    final t = w.seed.trim();
    final words = t.isEmpty ? 0 : t.split(RegExp(r'\s+')).length;
    final sub = words == 0 ? 'No seed saved' : '$words words saved';
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: PressScale(
        onTap: () => _openWallet(w),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: const BoxDecoration(
                  color: AppColors.purpleSoft,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.key_rounded,
                    color: AppColors.purple, size: 21),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(w.name, style: AppText.titleSmall()),
                    const SizedBox(height: 1),
                    Text(sub, style: AppText.caption()),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded,
                  color: AppColors.textMuted),
            ],
          ),
        ),
      ),
    );
  }

  Widget _body() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator.adaptive());
    }
    if (_loadFailed) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'Could not read the vault on this device. Nothing was changed.',
            textAlign: TextAlign.center,
            style: AppText.caption(),
          ),
        ),
      );
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 40),
      children: [
        _banner(),
        if (_wallets.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 24),
            child: Center(
              child: Text('No wallets saved yet.', style: AppText.caption()),
            ),
          ),
        for (final w in _wallets) _tile(w),
        const SizedBox(height: 20),
        Align(
          alignment: Alignment.centerLeft,
          child: _pill('Add wallet', Icons.add_rounded, () => _openWallet(null)),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text('Seed Vault', style: AppText.titleSmall()),
      ),
      body: _body(),
    );
  }
}

class _WalletScreen extends StatefulWidget {
  final VaultWallet? wallet;
  final Future<bool> Function(VaultWallet w) onSave;
  final Future<bool> Function(String id) onDelete;

  const _WalletScreen({
    required this.wallet,
    required this.onSave,
    required this.onDelete,
  });

  @override
  State<_WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<_WalletScreen>
    with WidgetsBindingObserver {
  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _seedCtrl = TextEditingController();
  final TextEditingController _passCtrl = TextEditingController();
  late String _id;
  late bool _editing;
  bool _isSaved = false;
  String _name = '';
  String _seed = '';
  String _pass = '';
  bool _showSeed = false;
  bool _showPass = false;
  bool _showPassInput = false;
  bool _copiedSeed = false;
  bool _copiedPass = false;
  bool _saveFailed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final w = widget.wallet;
    if (w == null) {
      _id = 'w_${DateTime.now().microsecondsSinceEpoch}';
      _editing = true;
    } else {
      _id = w.id;
      _name = w.name;
      _seed = w.seed;
      _pass = w.password;
      _nameCtrl.text = _name;
      _seedCtrl.text = _seed;
      _passCtrl.text = _pass;
      _editing = false;
      _isSaved = true;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _nameCtrl.dispose();
    _seedCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      if (_showSeed || _showPass || _showPassInput) {
        setState(() {
          _showSeed = false;
          _showPass = false;
          _showPassInput = false;
        });
      }
    }
  }

  Future<void> _save() async {
    final typed = _nameCtrl.text.trim();
    final name = typed.isEmpty ? 'Wallet' : typed;
    final seed = _seedCtrl.text.trim();
    final pass = _passCtrl.text;
    final ok = await widget.onSave(
      VaultWallet(id: _id, name: name, seed: seed, password: pass),
    );
    if (!mounted) return;
    HapticFeedback.selectionClick();
    setState(() {
      _saveFailed = !ok;
      if (ok) {
        _name = name;
        _seed = seed;
        _pass = pass;
        _isSaved = true;
        _editing = false;
        _showSeed = false;
        _showPass = false;
      }
    });
  }

  void _cancelEdit() {
    if (!_isSaved) {
      Navigator.of(context).pop();
      return;
    }
    _nameCtrl.text = _name;
    _seedCtrl.text = _seed;
    _passCtrl.text = _pass;
    setState(() {
      _editing = false;
      _saveFailed = false;
    });
  }

  Future<void> _delete() async {
    final yes = await showCupertinoDialog<bool>(
      context: context,
      builder: (ctx) => CupertinoAlertDialog(
        title: const Text('Delete this wallet?'),
        content: const Text(
            'This removes its seed code and password from this phone.'),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (yes != true || !mounted) return;
    final ok = await widget.onDelete(_id);
    if (!mounted) return;
    if (ok) Navigator.of(context).pop();
  }

  Future<void> _copy(String text, bool isSeed) async {
    await _copyAndAutoClear(text);
    if (!mounted) return;
    setState(() {
      if (isSeed) {
        _copiedSeed = true;
      } else {
        _copiedPass = true;
      }
    });
    await Future<void>.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    setState(() {
      _copiedSeed = false;
      _copiedPass = false;
    });
  }

  Widget _editBody() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _card(
          'Wallet name',
          TextField(
            controller: _nameCtrl,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
              border: InputBorder.none,
              isDense: true,
              hintText: 'For example Trust Wallet',
              hintStyle: AppText.caption(),
            ),
          ),
        ),
        _card(
          'Seed code',
          TextField(
            controller: _seedCtrl,
            minLines: 3,
            maxLines: 3,
            autocorrect: false,
            enableSuggestions: false,
            enableIMEPersonalizedLearning: false,
            keyboardType: TextInputType.multiline,
            decoration: InputDecoration(
              border: InputBorder.none,
              isDense: true,
              hintText: 'Type or paste your seed words',
              hintStyle: AppText.caption(),
            ),
          ),
        ),
        _card(
          'Password',
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _passCtrl,
                  obscureText: !_showPassInput,
                  autocorrect: false,
                  enableSuggestions: false,
                  enableIMEPersonalizedLearning: false,
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    isDense: true,
                    hintText: 'Wallet password',
                    hintStyle: AppText.caption(),
                  ),
                ),
              ),
              GestureDetector(
                onTap: () => setState(() => _showPassInput = !_showPassInput),
                child: Icon(
                  _showPassInput
                      ? Icons.visibility_off_rounded
                      : Icons.visibility_rounded,
                  size: 20,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
        ),
        if (_saveFailed) ...[
          const SizedBox(height: 10),
          Text('Could not save on this device.', style: AppText.caption()),
        ],
        const SizedBox(height: 18),
        PressScale(
          onTap: _save,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 16),
            decoration: BoxDecoration(
              color: AppColors.purple,
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Center(
              child: Text(
                'Save',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Align(
          alignment: Alignment.centerLeft,
          child: _pill('Cancel', Icons.close_rounded, _cancelEdit),
        ),
      ],
    );
  }

  Widget _viewBody() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _viewCard(
          'Seed code',
          _seed,
          _showSeed,
          _copiedSeed,
          () => setState(() => _showSeed = !_showSeed),
          () => _copy(_seed, true),
        ),
        _viewCard(
          'Password',
          _pass,
          _showPass,
          _copiedPass,
          () => setState(() => _showPass = !_showPass),
          () => _copy(_pass, false),
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            _pill('Edit', Icons.edit_rounded, () {
              _nameCtrl.text = _name;
              _seedCtrl.text = _seed;
              _passCtrl.text = _pass;
              setState(() => _editing = true);
            }),
            const SizedBox(width: 10),
            _pill('Delete', Icons.delete_outline_rounded, _delete,
                danger: true),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(_isSaved ? _name : 'New wallet',
            style: AppText.titleSmall()),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 40),
        children: [
          _editing ? _editBody() : _viewBody(),
        ],
      ),
    );
  }
}
