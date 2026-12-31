import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:lebar_book/app/app_lock_gate.dart';
import 'package:lebar_book/app/home_shell.dart';
import 'package:lebar_book/app/theme/app_theme.dart';
import 'package:lebar_book/core/i18n/app_languages.dart';
import 'package:lebar_book/features/onboarding/pages/onboarding_page.dart';
import 'package:lebar_book/features/reports_settings/state/settings_controller.dart';
import 'package:lebar_book/services/app_review_service.dart';
import 'package:lebar_book/services/widget_bridge_service.dart';
import 'package:provider/provider.dart';

class LebarApp extends StatefulWidget {
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();
  const LebarApp({super.key});

  @override
  State<LebarApp> createState() => _LebarAppState();
}

class _LebarAppState extends State<LebarApp> {
  @override
  void initState() {
    super.initState();
    AppReviewService.attachNavigatorKey(LebarApp.navigatorKey);
    WidgetBridgeService.initialize();
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsController>();

    return MaterialApp(
      navigatorKey: LebarApp.navigatorKey,
      title: 'Lebar Book',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(settings.accentColor),
      darkTheme: AppTheme.dark(settings.accentColor),
      themeMode: settings.themeMode,
      locale: Locale(settings.languageCode),
      supportedLocales: AppLanguages.locales,
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) =>
          AppLockGate(child: child ?? const SizedBox.shrink()),
      home: settings.onboardingDone
          ? const HomeShell()
          : const OnboardingPage(),
    );
  }
}
