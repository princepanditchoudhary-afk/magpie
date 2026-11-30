import 'package:flutter/material.dart';

/// Global theme mode. Dark mode wiring comes in the next step.
final ValueNotifier<ThemeMode> themeModeNotifier =
    ValueNotifier<ThemeMode>(ThemeMode.light);
