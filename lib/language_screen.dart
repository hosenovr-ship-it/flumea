import 'package:flutter/material.dart';
import 'language_controller.dart';
import 'flumea_localizations.dart';

class LanguageScreen extends StatelessWidget {
  const LanguageScreen({super.key});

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
          separatorBuilder: (_, __) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            final language = FlumeaLanguageController.languages[index];
            final selected = locale.languageCode == language.code;
            return Material(
              color: isDark ? const Color(0xFF1B2633) : Colors.white,
              borderRadius: BorderRadius.circular(16),
              child: ListTile(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                leading: Container(
                  width: 46,
                  height: 46,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF263544) : const Color(0xFFF1F6FB),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isDark ? const Color(0xFF3A4A59) : const Color(0xFFE2EAF2),
                    ),
                  ),
                  child: Text(
                    language.flag,
                    style: const TextStyle(fontSize: 25, height: 1.0),
                  ),
                ),
                title: Text(language.nativeName,
                    style: TextStyle(color: foreground, fontWeight: FontWeight.w600)),
                subtitle: Text(language.name),
                trailing: selected
                    ? const Icon(Icons.check_circle, color: Color(0xFF1976D2))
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
