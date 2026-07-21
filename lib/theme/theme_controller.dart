import 'package:flutter/material.dart';

/// App-wide light/dark switch. A single global notifier is enough here —
/// no screen needs to write to it except the toggle button on the home
/// screen, and every screen reads the resolved theme via [AppPaletteX].
class ThemeController extends ValueNotifier<ThemeMode> {
  ThemeController() : super(ThemeMode.dark);

  void toggle() {
    value = value == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
  }
}

final themeController = ThemeController();
