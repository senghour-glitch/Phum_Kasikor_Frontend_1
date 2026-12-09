import 'package:flutter/material.dart';
import 'package:get/get.dart';

class LangController extends GetxController {
  final currentLocale = const Locale('en').obs;

  static const supportedLocales = [Locale('en'), Locale('km')];

  void setLocale(Locale locale) {
    if (supportedLocales.contains(locale)) {
      currentLocale.value = locale;
      Get.updateLocale(locale);
    }
  }

  void toggleLocale() {
    final current = currentLocale.value;
    final next = current.languageCode == 'en'
        ? const Locale('km')
        : const Locale('en');
    setLocale(next);
  }

  String get currentLanguageCode => currentLocale.value.languageCode;

  String get languageName {
    switch (currentLocale.value.languageCode) {
      case 'km':
        return 'Khmer';
      case 'en':
      default:
        return 'English';
    }
  }

  bool get isKhmer => currentLocale.value.languageCode == 'km';

  void toggle() => toggleLocale();
}
