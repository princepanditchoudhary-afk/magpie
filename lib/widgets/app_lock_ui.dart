import '../core/app_extras.dart';
import '../core/app_settings.dart';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'face_id_card.dart';
import 'package:flutter/services.dart';
import '../core/app_colors.dart';
import '../core/app_lock.dart';
import '../core/app_text.dart';
import 'press_scale.dart';

class PinEntryView extends StatefulWidget {
  final String title;
  final String subtitle;
  final Future<bool> Function(String pin) onSubmit;
  final VoidCallback? onCancel;
  final Future<void> Function()? onBiometric;
  final int? length;

  const PinEntryView({
    super.key,
    required this.title,
    required this.subtitle,
    required this.onSubmit,
    this.onCancel,
    this.onBiometric,
    this.length,
  });

  @override
  State<PinEntryView> createState() => _PinEntryViewState();
}

class _PinEntryViewState extends State<PinEntryView>
    with SingleTickerProviderStateMixin {
  String _pin = '';
  bool _busy = false;
  bool _error = false;
  late final AnimationController _shake;
  int get _len => widget.length ?? AppLock.pinLength;

  @override
  void initState() {
    super.initState();
    _shake = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 380),
    );
  }

  @override
  void dispose() {
    _shake.dispose();
    super.dispose();
  }

  Future<void> _tap(String d) async {
    if (_busy || _pin.length >= _len) return;
    if (AppLock.lockSecondsLeft() > 0) {
      HapticFeedback.heavyImpact();
      setState(() {
        _pin = '';
        _error = true;
      });
      _shake.forward(from: 0);
      return;
    }
    HapticFeedback.selectionClick();
    setState(() {
      _pin += d;
      _error = false;
    });
    if (_pin.length == _len) {
      _busy = true;
      final entered = _pin;
      await Future<void>.delayed(const Duration(milliseconds: 120));
      final ok = await widget.onSubmit(entered);
      if (!mounted) return;
      if (!ok) {
        HapticFeedback.heavyImpact();
        setState(() => _error = true);
        _shake.forward(from: 0);
      }
      setState(() => _pin = '');
      _busy = false;
    }
  }

  void _back() {
    if (_busy || _pin.isEmpty) return;
    HapticFeedback.selectionClick();
    setState(() => _pin = _pin.substring(0, _pin.length - 1));
  }

  Widget _circle({Widget? child, VoidCallback? onTap}) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: PressScale(
        onTap: onTap,
        haptic: false,
        child: Container(
          width: 74,
          height: 74,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: child == null ? Colors.transparent : const Color(0x24FFFFFF),
            shape: BoxShape.circle,
          ),
          child: child,
        ),
      ),
    );
  }

  Widget _key(String d) => _circle(
        child: Text(d, style: AppText.titleLarge().copyWith(color: Colors.white, fontWeight: FontWeight.w400, fontSize: 32)),
        onTap: () => _tap(d),
      );

  Widget _row(List<Widget> c) => Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: c,
      );

  Widget _pad() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _row([_key('1'), _key('2'), _key('3')]),
        _row([_key('4'), _key('5'), _key('6')]),
        _row([_key('7'), _key('8'), _key('9')]),
        _row([
          widget.onBiometric == null
              ? _circle()
              : _circle(
                  child: const Icon(Icons.fingerprint_rounded,
                      color: Colors.white, size: 30),
                  onTap: () => widget.onBiometric!(),
                ),
          _key('0'),
          _circle(
            child: const Icon(Icons.backspace_outlined,
                color: Colors.white, size: 24),
            onTap: _back,
          ),
        ]),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Spacer(flex: 2),
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            color: const Color(0x1FFFFFFF),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.lock_rounded, color: Colors.white, size: 28),
        ),
        const SizedBox(height: 22),
        Text(widget.title, style: AppText.titleMedium(color: Colors.white)),
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40),
          child: Text(
            _error ? AppLock.errorMessage() : widget.subtitle,
            textAlign: TextAlign.center,
            style: AppText.caption(
              color: _error ? AppColors.badgeRed : const Color(0xFFD1D1D6),
            ),
          ),
        ),
        const SizedBox(height: 28),
        AnimatedBuilder(
          animation: _shake,
          builder: (_, child) => Transform.translate(
            offset: Offset(
              math.sin(_shake.value * math.pi * 6) * 10 * (1 - _shake.value),
              0,
            ),
            child: child,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(_len, (i) {
              final filled = i < _pin.length;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                width: 16,
                height: 16,
                margin: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: filled ? Colors.white : Colors.transparent,
                  border: Border.all(
                    color: Colors.white,
                    width: 1.5,
                  ),
                ),
              );
            }),
          ),
        ),
        const Spacer(),
        _pad(),
        const SizedBox(height: 16),
        if (widget.onCancel != null)
          PressScale(
            onTap: widget.onCancel,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
              child: Text('Cancel',
                  style: AppText.bodyMedium(color: Colors.white)),
            ),
          )
        else
          const SizedBox(height: 48),
        const SizedBox(height: 12),
      ],
    );
  }
}

class AppLockGate extends StatefulWidget {
  final Widget child;
  const AppLockGate({super.key, required this.child});

  @override
  State<AppLockGate> createState() => _AppLockGateState();
}

class _AppLockGateState extends State<AppLockGate> with WidgetsBindingObserver {
  bool _locked = AppLock.enabled.value;
  bool _bioBusy = false;
  DateTime? _pausedAt;
  static const Duration _grace = Duration(seconds: 15);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    AppLock.enabled.addListener(_onEnabledChanged);
    if (_locked) {
      Future<void>.delayed(const Duration(milliseconds: 350), _tryBiometric);
    }
  }

  bool _faceCard = false;
  bool _cover = false;

  Future<void> _tryBiometric() async {
    if (!mounted || !_locked || _bioBusy) return;
    final useFace = AppLock.faceIdEnabled.value;
    if (!AppLock.biometricEnabled.value && !useFace) return;
    _bioBusy = true;
    if (useFace) {
      setState(() => _faceCard = true);
      return;
    }
    final ok = await AppLock.authenticateBiometric('Unlock VORTX');
    _bioBusy = false;
    if (!mounted) return;
    if (ok) {
      setState(() => _locked = false);
    } else {
      setState(() {});
    }
  }

  void _faceDone(bool ok) {
    _bioBusy = false;
    if (!mounted) return;
    setState(() {
      _faceCard = false;
      if (ok) _locked = false;
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    AppLock.enabled.removeListener(_onEnabledChanged);
    super.dispose();
  }

  void _onEnabledChanged() {
    if (!AppLock.enabled.value && _locked) {
      setState(() => _locked = false);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (AppLock.enabled.value && mounted) {
      final c = state != AppLifecycleState.resumed;
      if (c != _cover) setState(() => _cover = c);
    }
    if (state == AppLifecycleState.paused) {
      _pausedAt = DateTime.now();
      AppExtras.load();
    } else if (state == AppLifecycleState.resumed) {
      final t = _pausedAt;
      _pausedAt = null;
      if (t != null &&
          AppLock.enabled.value &&
          !_locked &&
          DateTime.now().difference(t) >= AppExtras.grace(_grace)) {
        setState(() => _locked = true);
        Future<void>.delayed(const Duration(milliseconds: 350), _tryBiometric);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Stack(
        children: [
          Positioned.fill(child: widget.child),
          if (_locked)
            Positioned.fill(
              child: ReverseDark(child: Material(
                color: const Color(0xFF0B0B0D),
                child: SafeArea(
                  child: PinEntryView(
                    title: 'Enter PIN',
                    subtitle: AppLock.lastBioError == null
                        ? 'Unlock VORTX'
                        : 'Fingerprint: ${AppLock.lastBioError}',
                    onBiometric:
                        (AppLock.biometricEnabled.value || AppLock.faceIdEnabled.value)
                            ? _tryBiometric
                            : null,
                    onSubmit: (p) async {
                      if (AppLock.verify(p)) {
                        AppExtras.tap();
                        setState(() => _locked = false);
                        return true;
                      }
                      return false;
                    },
                  ),
                ),
              )),
            ),
          if (_cover)
            const Positioned.fill(
              child: ReverseDark(
                child: ColoredBox(color: Color(0xFF0B0B0D)),
              ),
            ),
          if (_locked && _faceCard)
            Positioned.fill(
              child: FaceIdOverlay(
                task: () => AppLock.authenticateBiometric('Unlock VORTX'),
                onDone: _faceDone,
              ),
            ),
        ],
      ),
    );
  }
}

class PinSetupScreen extends StatefulWidget {
  final bool changing;
  const PinSetupScreen({super.key, this.changing = false});

  static Future<bool> open(BuildContext context, {bool changing = false}) async {
    final r = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        fullscreenDialog: true,
        builder: (_) => PinSetupScreen(changing: changing),
      ),
    );
    return r ?? false;
  }

  @override
  State<PinSetupScreen> createState() => _PinSetupScreenState();
}

class _PinSetupScreenState extends State<PinSetupScreen> {
  String? _first;
  String? _note;

  Future<bool> _submit(String p) async {
    if (_first == null) {
      setState(() {
        _first = p;
        _note = null;
      });
      return true;
    }
    if (p != _first) {
      setState(() {
        _first = null;
        _note = 'PINs did not match. Start again.';
      });
      return false;
    }
    final ok = await AppLock.setPin(p);
    if (!mounted) return true;
    if (ok) {
      Navigator.of(context).pop(true);
    } else {
      setState(() {
        _first = null;
        _note = 'Could not save the PIN on this device.';
      });
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final first = _first == null;
    return ReverseDark(child: Scaffold(
      backgroundColor: const Color(0xFF0B0B0D),
      body: SafeArea(
        child: PinEntryView(
          key: ValueKey<bool>(first),
          length: AppLock.newPinLength,
          title: first
              ? (widget.changing ? 'New PIN' : 'Create a PIN')
              : 'Confirm PIN',
          subtitle: first
              ? (_note ?? 'Choose a 6-digit PIN')
              : 'Enter the same PIN again',
          onCancel: () => Navigator.of(context).pop(false),
          onSubmit: _submit,
        ),
      ),
    ));
  }
}

class PinVerifyScreen extends StatelessWidget {
  final String title;
  const PinVerifyScreen({super.key, required this.title});

  static Future<bool> open(
    BuildContext context, {
    String title = 'Enter current PIN',
  }) async {
    final r = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        fullscreenDialog: true,
        builder: (_) => PinVerifyScreen(title: title),
      ),
    );
    return r ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return ReverseDark(child: Scaffold(
      backgroundColor: const Color(0xFF0B0B0D),
      body: SafeArea(
        child: PinEntryView(
          title: title,
          subtitle: 'Confirm it is you',
          onCancel: () => Navigator.of(context).pop(false),
          onSubmit: (p) async {
            if (AppLock.verify(p)) {
              Navigator.of(context).pop(true);
              return true;
            }
            return false;
          },
        ),
      ),
    ));
  }
}
