import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FlumeaLocalizationController {
  FlumeaLocalizationController._();

  static const String _storageKey = 'flumea_language_code';
  static const List<Locale> supportedLocales = [
    Locale('ar'), Locale('en'), Locale('fr'), Locale('es'), Locale('de'),
    Locale('tr'), Locale('pt'), Locale('zh'), Locale('ja'), Locale('ru'),
  ];

  static final ValueNotifier<Locale> locale = ValueNotifier(const Locale('ar'));

  static const Map<String, String> languageNames = {
    'ar': 'العربية', 'en': 'English', 'fr': 'Français', 'es': 'Español',
    'de': 'Deutsch', 'tr': 'Türkçe', 'pt': 'Português', 'zh': '中文',
    'ja': '日本語', 'ru': 'Русский',
  };

  static bool get isRtl => locale.value.languageCode == 'ar';

  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_storageKey);
    if (saved != null && languageNames.containsKey(saved)) {
      locale.value = Locale(saved);
    }
  }

  static Future<void> setLanguage(String languageCode) async {
    if (!languageNames.containsKey(languageCode)) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, languageCode);
    locale.value = Locale(languageCode);
  }
}
