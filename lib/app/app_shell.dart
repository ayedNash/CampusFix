import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../core/theme/app_spacing.dart';
import '../features/home/home_screen.dart';
import '../features/report/report_screen.dart';
import '../features/settings/service_config_controller.dart';
import '../features/settings/settings_controller.dart';
import '../features/settings/settings_screen.dart';
import '../features/triage/triage_controller.dart';
import '../l10n/app_localizations.dart';
import '../shared/widgets/campusfix_logo.dart';

enum _Destination { home, report, settings }

class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.settings,
    required this.serviceConfig,
    required this.triage,
    required this.showMockAnalysis,
  });

  final SettingsController settings;
  final ServiceConfigController serviceConfig;
  final TriageController triage;
  final bool showMockAnalysis;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  var _destination = _Destination.home;
  PreferenceNotice? _shownNotice;

  @override
  void initState() {
    super.initState();
    widget.settings.addListener(_showPreferenceNotice);
    _showPreferenceNotice();
  }

  @override
  void dispose() {
    widget.settings.removeListener(_showPreferenceNotice);
    super.dispose();
  }

  void _showPreferenceNotice() {
    final notice = widget.settings.notice;
    if (notice == _shownNotice) return;
    _shownNotice = notice;
    if (notice == null) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || notice != widget.settings.notice) return;
      final strings = AppLocalizations.of(context)!;
      final message = switch (notice) {
        PreferenceNotice.loadFailed => strings.preferencesLoadFailed,
        PreferenceNotice.saved => strings.preferencesSaved,
        PreferenceNotice.saveFailed => strings.preferencesSaveFailed,
        PreferenceNotice.reset => strings.preferencesReset,
        PreferenceNotice.resetFailed => strings.preferencesResetFailed,
      };
      ScaffoldMessenger.of(context)
        ..removeCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  void _select(_Destination destination) {
    if (_destination == destination) return;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _destination = destination);
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final isHome = _destination == _Destination.home;

    return PopScope<Object?>(
      canPop: isHome,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _select(_Destination.home);
      },
      child: Scaffold(
        appBar: isHome
            ? AppBar(
                titleSpacing: AppSpacing.standard,
                toolbarHeight: _brandBarHeight(context),
                title: const _HomeBrand(),
                actions: [
                  IconButton(
                    tooltip: strings.settings,
                    onPressed: () => _select(_Destination.settings),
                    icon: const Icon(Icons.settings_outlined),
                  ),
                  const SizedBox(width: AppSpacing.extraSmall),
                ],
              )
            : AppBar(
                title: Text(
                  _destination == _Destination.report
                      ? strings.reportFault
                      : strings.settings,
                ),
              ),
        body: IndexedStack(
          index: _destination.index,
          children: [
            HomeScreen(
              onReport: () => _select(_Destination.report),
              showPlannedWorkflow: widget.showMockAnalysis,
            ),
            TickerMode(
              enabled: _destination == _Destination.report,
              child: ReportScreen(
                triage: widget.triage,
                showMockAnalysis: widget.showMockAnalysis,
                onHome: () => _select(_Destination.home),
                onOpenSettings: () => _select(_Destination.settings),
              ),
            ),
            SettingsScreen(
              settings: widget.settings,
              service: widget.serviceConfig,
            ),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _destination.index,
          onDestinationSelected: (index) => _select(_Destination.values[index]),
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.home_outlined),
              selectedIcon: const Icon(Icons.home),
              label: strings.home,
            ),
            NavigationDestination(
              icon: const Icon(Icons.assignment_outlined),
              selectedIcon: const Icon(Icons.assignment),
              label: strings.report,
            ),
            NavigationDestination(
              icon: const Icon(Icons.settings_outlined),
              selectedIcon: const Icon(Icons.settings),
              label: strings.settings,
            ),
          ],
        ),
      ),
    );
  }

  double _brandBarHeight(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context);
    return math.max(
      kToolbarHeight,
      scale.scale(20) * 1.3 + scale.scale(12) * 1.35 + AppSpacing.standard,
    );
  }
}

class _HomeBrand extends StatelessWidget {
  const _HomeBrand();

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Row(
      spacing: AppSpacing.medium,
      children: [
        const CampusFixLogo(size: 40, decorative: true),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final showTagline =
                  constraints.maxWidth >=
                  MediaQuery.textScalerOf(context).scale(140);
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    strings.appName,
                    style: theme.textTheme.titleLarge,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (showTagline)
                    Text(
                      strings.tagline,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}
