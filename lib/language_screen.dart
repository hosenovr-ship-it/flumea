import 'dart:async';

import 'package:flutter/material.dart';
import 'language_controller.dart';
import 'flumea_localizations.dart';
import 'services/flumea_notification_service.dart';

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
          separatorBuilder: (_, index) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            final language = FlumeaLanguageController.languages[index];
            final selected = locale.languageCode == language.code;
            return Material(
              color: isDark ? const Color(0xFF1B2633) : Colors.white,
              borderRadius: BorderRadius.circular(16),
              child: ListTile(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                leading: Text(language.flag, style: const TextStyle(fontSize: 27)),
                title: Text(language.nativeName,
                    style: TextStyle(color: foreground, fontWeight: FontWeight.w600)),
                subtitle: Text(language.name),
                trailing: selected
                    ? const Icon(Icons.check_circle, color: Color(0xFF1976D2))
                    : const Icon(Icons.circle_outlined),
                onTap: () async {
                  await FlumeaLanguageController.setLanguage(language.code);
                  if (context.mounted) Navigator.pop(context);
                  unawaited(
                    FlumeaNotificationService.instance.refreshLocalizedReminders(),
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }
}
