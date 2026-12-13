import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'login_screen.dart';
import 'home_screen.dart';
import 'theme_controller.dart';
import 'services/flumea_notification_service.dart';
import 'localization_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await FlumeaNotificationService.instance.initialize();

  await Supabase.initialize(
    url: 'https://mmmypwmdzkjmsdhmjdfd.supabase.co',
    publishableKey: 'sb_publishable_RlA_bgKUcEqSRli1CzJTHA_-6g3mOxs',
  );

  await FlumeaThemeController.load();
  await FlumeaLocalizationController.load();

  runApp(const FlumeaApp());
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
        // Supabase may briefly emit an auth event without a session payload
        // while restoring a persisted session. Prefer the live client session.
        final session = snapshot.data?.session ?? auth.currentSession;

        if (session != null) {
          return const HomeScreen();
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
    return ValueListenableBuilder<Locale>(
      valueListenable: FlumeaLocalizationController.locale,
      builder: (context, locale, _) => ValueListenableBuilder<ThemeMode>(
      valueListenable: FlumeaThemeController.mode,
      builder: (context, themeMode, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'FLUMEA',
          locale: locale,
          supportedLocales: FlumeaLocalizationController.supportedLocales,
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
          builder: (context, child) => Directionality(
            textDirection: locale.languageCode == 'ar' ? TextDirection.rtl : TextDirection.ltr,
            child: child ?? const SizedBox.shrink(),
          ),
          home: const _AuthGate(),
        );
      },
    ),
    );
  }
}
