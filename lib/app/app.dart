import 'dart:async';

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import '../features/settings/settings_controller.dart';
import '../features/splash/splash_screen.dart';
import '../features/triage/triage_controller.dart';
import '../l10n/app_localizations.dart';
import '../services/mock_triage_service.dart';
import '../services/preferences_service.dart';
import '../services/triage_service.dart';
import 'app_shell.dart';

class CampusFixApp extends StatefulWidget {
  const CampusFixApp({
    super.key,
    this.preferences,
    this.startupReady,
    this.triageService,
    this.showMockAnalysis = true,
  });

  final PreferencesService? preferences;

  /// Optional session service. The caller retains ownership.
  final TriageService? triageService;
  final bool showMockAnalysis;

  /// Supply this only when startup has work to finish. Readiness is permanent
  /// for this app session. The caller owns the listenable.
  final ValueListenable<bool>? startupReady;

  @override
  State<CampusFixApp> createState() => _CampusFixAppState();
}

class _CampusFixAppState extends State<CampusFixApp> {
  late final TriageController _triage;
  late final bool _showMockAnalysis;
  late final _settings = SettingsController(preferences: widget.preferences);

  @override
  void initState() {
    super.initState();
    final service = widget.triageService;
    _showMockAnalysis = service == null || widget.showMockAnalysis;
    _triage = TriageController(service: service ?? MockTriageService());
    unawaited(_settings.initialize());
  }

  @override
  void dispose() {
    _triage.dispose();
    _settings.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final readiness = widget.startupReady;
    final shell = AppShell(
      settings: _settings,
      triage: _triage,
      showMockAnalysis: _showMockAnalysis,
    );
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
