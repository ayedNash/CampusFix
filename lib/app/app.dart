import 'dart:async';

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import '../features/settings/settings_controller.dart';
import '../features/splash/splash_screen.dart';
import '../l10n/app_localizations.dart';
import '../services/preferences_service.dart';
import 'app_shell.dart';

class CampusFixApp extends StatefulWidget {
  const CampusFixApp({super.key, this.preferences, this.startupReady});

  final PreferencesService? preferences;

  /// Supply this only when startup has work to finish. Readiness is permanent
  /// for this app session. The caller owns the listenable.
  final ValueListenable<bool>? startupReady;

  @override
  State<CampusFixApp> createState() => _CampusFixAppState();
}

class _CampusFixAppState extends State<CampusFixApp> {
  late final _settings = SettingsController(preferences: widget.preferences);

  @override
  void initState() {
    super.initState();
    unawaited(_settings.initialize());
  }

  @override
  void dispose() {
    _settings.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final readiness = widget.startupReady;
    final shell = AppShell(settings: _settings);
    return ListenableBuilder(
      listenable: _settings,
      child: readiness == null
          ? shell
          : ValueListenableBuilder(
              valueListenable: readiness,
              child: shell,
              builder: (context, ready, child) =>
                  ready ? child! : const SplashScreen(),
            ),
      builder: (context, child) => MaterialApp(
        onGenerateTitle: (context) => AppLocalizations.of(context)!.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: _settings.themeMode,
        themeAnimationDuration: Duration.zero,
        locale: _settings.locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: _settings.isInitialized ? child : const SplashScreen(),
      ),
    );
  }
}
