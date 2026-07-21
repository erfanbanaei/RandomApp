import 'package:flutter/material.dart';

/// App-wide language switch. Defaults to Persian; toggling flips to English.
/// A single global notifier mirrors [ThemeController] — no need for a
/// heavier state-management approach for one on/off switch.
class LocaleController extends ValueNotifier<Locale> {
  LocaleController() : super(const Locale('fa'));

  void toggle() {
    value = value.languageCode == 'fa' ? const Locale('en') : const Locale('fa');
  }
}

final localeController = LocaleController();
