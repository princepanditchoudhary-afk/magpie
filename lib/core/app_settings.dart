import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Global theme mode, saved on the device.
final ValueNotifier<ThemeMode> themeModeNotifier =
    ValueNotifier<ThemeMode>(ThemeMode.light);

const String _kDarkKey = 'magpie_dark_mode_v1';

Future<void> initAppSettings() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(_kDarkKey) ?? false) {
      themeModeNotifier.value = ThemeMode.dark;
    }
  } catch (_) {}
  themeModeNotifier.addListener(() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_kDarkKey, themeModeNotifier.value == ThemeMode.dark);
    } catch (_) {}
  });
}

/// Smart-invert: flips light/dark but keeps hues (purple stays purple).
const ColorFilter kDarkColorFilter = ColorFilter.matrix(<double>[
  0.574, -1.430, -0.144, 0, 255,
  -0.426, -0.430, -0.144, 0, 255,
  -0.426, -1.430, 0.856, 0, 255,
  0, 0, 0, 1, 0,
]);

/// Applying the filter a second time cancels it, so the child keeps its
/// original colors in dark mode (used for cards and the splash).
class ReverseDark extends StatefulWidget {
  final Widget child;
  const ReverseDark({super.key, required this.child});

  @override
  State<ReverseDark> createState() => _ReverseDarkState();
}

class _ReverseDarkState extends State<ReverseDark> {
  final GlobalKey _k = GlobalKey();

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeModeNotifier,
      builder: (_, mode, __) {
        final c = KeyedSubtree(key: _k, child: widget.child);
        if (mode == ThemeMode.dark) {
          return ColorFiltered(colorFilter: kDarkColorFilter, child: c);
        }
        return c;
      },
    );
  }
}
