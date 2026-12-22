import 'dart:async';

import 'package:flutter/foundation.dart' show ValueListenable, kDebugMode;
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import '../features/settings/service_config_controller.dart';
import '../features/settings/settings_controller.dart';
import '../features/splash/splash_screen.dart';
import '../features/triage/triage_controller.dart';
import '../l10n/app_localizations.dart';
import '../models/service_configuration.dart';
import '../services/api_triage_service.dart';
import '../services/preferences_service.dart';
import '../services/service_config_repository.dart';
import '../services/triage_service.dart';
import 'app_shell.dart';

class CampusFixApp extends StatefulWidget {
  const CampusFixApp({
    super.key,
    this.preferences,
    this.serviceConfigRepository,
    this.startupReady,
    this.triageService,
    this.showMockAnalysis = true,
    this.triageClientFactory,
  });

  final PreferencesService? preferences;
  final ServiceConfigRepository? serviceConfigRepository;

  /// Optional session service. The caller retains ownership.
  final TriageService? triageService;
  final bool showMockAnalysis;
  final http.Client Function()? triageClientFactory;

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
  static const _debugHttpBaseUrl = String.fromEnvironment(
    'CAMPUSFIX_DEBUG_HTTP_BASE_URL',
  );
  late final _repository =
      widget.serviceConfigRepository ??
      ServiceConfigRepository(
        preferences: widget.preferences ?? PreferencesService(),
      );
  late final _serviceConfig = ServiceConfigController(repository: _repository);

  @override
  void initState() {
    super.initState();
    final service = widget.triageService;
    final debugBase = kDebugMode
        ? ServiceConfigurationValidation.parseBaseUrl(_debugHttpBaseUrl).$1
        : null;
    _showMockAnalysis = service != null && widget.showMockAnalysis;
    _triage = TriageController(
      service:
          service ??
          ApiTriageService(
            repository: _repository,
            clientFactory: widget.triageClientFactory,
            allowedDebugHttpBaseUrl: debugBase?.scheme == 'http'
                ? debugBase.toString()
                : null,
          ),
    );
    unawaited(_settings.initialize());
    unawaited(_restoreServiceConfig());
  }

  Future<void> _restoreServiceConfig() async {
    await _serviceConfig.initialize();
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _triage.dispose();
    _settings.dispose();
    _serviceConfig.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final readiness = widget.startupReady;
    final shell = AppShell(
      settings: _settings,
      serviceConfig: _serviceConfig,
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
        home:
            _settings.isInitialized &&
                _serviceConfig.activity != ServiceConfigActivity.loading
            ? child
            : const SplashScreen(),
      ),
    );
  }
}
