import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'home_screen.dart';
import 'bottom_navigation.dart';
import 'login_screen.dart';
import 'theme_controller.dart';
import 'language_controller.dart';
import 'flumea_localizations.dart';
import 'services/flumea_notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Run independent startup tasks together instead of waiting for each
  // service one after another. Supabase must be ready before AuthGate builds.
  await Future.wait<void>([
    (() async {
      await Supabase.initialize(
        url: 'https://mmmypwmdzkjmsdhmjdfd.supabase.co',
        publishableKey: 'sb_publishable_RlA_bgKUcEqSRli1CzJTHA_-6g3mOxs',
      );
    })(),
    FlumeaThemeController.load(),
    FlumeaLanguageController.load(),
    FlumeaNotificationService.instance.initialize(),
  ]);

  runApp(const FlumeaApp());

  // Restore scheduled reminders after the first frame can be displayed.
  WidgetsBinding.instance.addPostFrameCallback((_) {
    unawaited(FlumeaNotificationService.instance.refreshLocalizedReminders());
  });
}

class _AuthGate extends StatelessWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context) {
    final auth = Supabase.instance.client.auth;

    return StreamBuilder<AuthState>(
      stream: auth.onAuthStateChange,
      initialData: AuthState(
        AuthChangeEvent.initialSession,
        auth.currentSession,
      ),
      builder: (context, snapshot) {
        // Keep the persisted session while Supabase restores its auth stream.
        final session = snapshot.data?.session ?? auth.currentSession;

        if (session != null) {
          return const FlumeaShell();
        }

        return const LoginScreen();
      },
    );
  }
}

class FlumeaApp extends StatelessWidget {
  const FlumeaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: FlumeaThemeController.mode,
      builder: (context, themeMode, _) {
        return ValueListenableBuilder<Locale>(
          valueListenable: FlumeaLanguageController.locale,
          builder: (context, locale, _) {
            return MaterialApp(
              debugShowCheckedModeBanner: false,
              title: 'FLUMEA',
              locale: locale,
              supportedLocales: FlumeaLocalizations.supportedLocales,
              localizationsDelegates: const [
                FlumeaLocalizations.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              themeMode: themeMode,
              theme: ThemeData(
                brightness: Brightness.light,
                colorScheme: ColorScheme.fromSeed(
                  seedColor: const Color(0xFF1976D2),
                  brightness: Brightness.light,
                ),
                scaffoldBackgroundColor: const Color(0xFFF7FAFC),
                useMaterial3: true,
              ),
              darkTheme: ThemeData(
                brightness: Brightness.dark,
                colorScheme: ColorScheme.fromSeed(
                  seedColor: const Color(0xFF1976D2),
                  brightness: Brightness.dark,
                ),
                scaffoldBackgroundColor: const Color(0xFF0F1720),
                useMaterial3: true,
              ),
              home: const _AuthGate(),
            );
          },
        );
      },
    );
  }
}
