import 'package:flutter/material.dart';
import 'language_controller.dart';
import 'flumea_localizations.dart';

class LanguageScreen extends StatelessWidget {
  const LanguageScreen({super.key});

  static const Map<String, String> _flags = {
    'ar': '🇮🇶',
    'en': '🇺🇸',
    'es': '🇪🇸',
    'fr': '🇫🇷',
    'de': '🇩🇪',
    'tr': '🇹🇷',
    'pt': '🇵🇹',
    'zh': '🇨🇳',
    'hi': '🇮🇳',
    'ja': '🇯🇵',
    'ru': '🇷🇺',
  };

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final foreground = Theme.of(context).colorScheme.onSurface;

    return Scaffold(
      appBar: AppBar(
        title: Text(FlumeaLocalizations.of(context).text('اللغة')),
        centerTitle: true,
      ),
      body: ValueListenableBuilder<Locale>(
        valueListenable: FlumeaLanguageController.locale,
        builder: (context, locale, _) => ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: FlumeaLanguageController.languages.length,
          separatorBuilder: (_, _) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            final language = FlumeaLanguageController.languages[index];
            final selected = locale.languageCode == language.code;
            return Material(
              color: isDark ? const Color(0xFF1B2633) : Colors.white,
              borderRadius: BorderRadius.circular(16),
              child: ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                leading: Container(
                  width: 64,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(7),
                    border: Border.all(
                      color: isDark
                          ? const Color(0xFF3A4A59)
                          : const Color(0xFFDCE4EC),
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x10000000),
                        blurRadius: 4,
                        offset: Offset(0, 1),
                      ),
                    ],
                  ),
                  child: Text(
                    _flags[language.code] ?? '🌐',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 38,
                      height: 1,
                    ),
                  ),
                ),
                title: Text(
                  language.nativeName,
                  style: TextStyle(
                    color: foreground,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: Text(language.name),
                trailing: selected
                    ? const Icon(
                        Icons.check_circle,
                        color: Color(0xFF1976D2),
                      )
                    : const Icon(Icons.circle_outlined),
                onTap: () async {
                  await FlumeaLanguageController.setLanguage(language.code);
                  if (context.mounted) Navigator.pop(context);
                },
              ),
            );
          },
        ),
      ),
    );
  }
}
