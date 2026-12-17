import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FlumeaLanguage {
  final String code;
  final String name;
  final String nativeName;
  final String flag;
  const FlumeaLanguage(this.code, this.name, this.nativeName, this.flag);

  Locale get locale => Locale.fromSubtags(
        languageCode: code,
        countryCode: code == 'zh' ? 'CN' : null,
      );
}

class FlumeaLanguageController {
  static const _languageKey = 'flumea_selected_language';
  static const _manualKey = 'flumea_language_selected_manually';

  static const languages = <FlumeaLanguage>[
    FlumeaLanguage('ar', 'Arabic', 'العربية', '🇮🇶'),
    FlumeaLanguage('en', 'English', 'English', '🇺🇸'),
    FlumeaLanguage('es', 'Spanish', 'Español', '🇪🇸'),
    FlumeaLanguage('fr', 'French', 'Français', '🇫🇷'),
    FlumeaLanguage('de', 'German', 'Deutsch', '🇩🇪'),
    FlumeaLanguage('tr', 'Turkish', 'Türkçe', '🇹🇷'),
    FlumeaLanguage('pt', 'Portuguese', 'Português', '🇵🇹'),
    FlumeaLanguage('zh', 'Chinese (Simplified)', '简体中文', '🇨🇳'),
    FlumeaLanguage('hi', 'Hindi', 'हिन्दी', '🇮🇳'),
    FlumeaLanguage('ja', 'Japanese', '日本語', '🇯🇵'),
    FlumeaLanguage('ru', 'Russian', 'Русский', '🇷🇺'),
  ];

  static final ValueNotifier<Locale> locale = ValueNotifier(const Locale('ar'));

  static String get languageCode => locale.value.languageCode;
  static bool get isRtl => languageCode == 'ar';

  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final manuallySelected = prefs.getBool(_manualKey) ?? false;
    final savedCode = prefs.getString(_languageKey);
    String code;
    if (manuallySelected && savedCode != null &&
        languages.any((language) => language.code == savedCode)) {
      code = savedCode;
    } else {
      final deviceCode = WidgetsBinding.instance.platformDispatcher.locale.languageCode;
      code = languages.any((language) => language.code == deviceCode)
          ? deviceCode
          : 'ar';
      await prefs.setString(_languageKey, code);
      await prefs.setBool(_manualKey, false);
    }
    locale.value = Locale.fromSubtags(
      languageCode: code,
      countryCode: code == 'zh' ? 'CN' : null,
    );
  }

  static Future<void> setLanguage(String code) async {
    if (!languages.any((language) => language.code == code)) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_languageKey, code);
    await prefs.setBool(_manualKey, true);
    locale.value = Locale.fromSubtags(
      languageCode: code,
      countryCode: code == 'zh' ? 'CN' : null,
    );
  }

  static FlumeaLanguage get selected => languages.firstWhere(
        (language) => language.code == languageCode,
        orElse: () => languages.first,
      );
}
