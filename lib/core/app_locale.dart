import 'package:flutter/material.dart';

/// App-wide locale state. The profile service syncs this with the saved setting.
class AppLocale {
  AppLocale._();

  static final ValueNotifier<Locale> value =
      ValueNotifier<Locale>(const Locale('en'));

  static void setLanguage(String language) {
    final locale = language == 'العربية' || language.toLowerCase() == 'arabic'
        ? const Locale('ar')
        : const Locale('en');
    if (value.value != locale) value.value = locale;
  }
}
