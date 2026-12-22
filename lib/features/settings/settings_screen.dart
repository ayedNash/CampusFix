import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_spacing.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/app_card.dart';
import 'service_config_controller.dart';
import 'settings_controller.dart';
import 'widgets/about_section.dart';
import 'widgets/connection_status_card.dart';
import 'widgets/service_config_section.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.settings,
    required this.service,
  });

  final SettingsController settings;
  final ServiceConfigController service;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  int _formRevision = 0;
  bool _resetting = false;

  Future<void> _confirmReset() async {
    if (_resetting ||
        widget.service.isBusy ||
        ModalRoute.of(context)?.isCurrent != true) {
      return;
    }
    final strings = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: Text(strings.resetSettingsTitle),
        content: Text(strings.resetSettingsMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(strings.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(strings.reset),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _resetting = true;
      _formRevision++;
    });
    final cleared = await widget.service.reset();
    if (!mounted) return;
    await widget.settings.reset(showSuccess: cleared);
    if (mounted) setState(() => _resetting = false);
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final settings = widget.settings;
    final service = widget.service;
    return SafeArea(
      top: false,
      bottom: false,
      child: SingleChildScrollView(
        primary: false,
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.all(AppSpacing.screenPadding),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListenableBuilder(
              listenable: Listenable.merge([settings, service]),
              builder: (context, _) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.standard,
                children: [
                  Text(
                    strings.settingsIntroduction,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  ServiceConfigSection(
                    key: ValueKey(_formRevision),
                    controller: service,
                    resetting: _resetting,
                  ),
                  ConnectionStatusCard(controller: service),
                  Text(strings.preferencesAutoSave),
                  _SettingsChoices(
                    heading: strings.language,
                    helper: strings.languagePreferenceHelper,
                    values: {
                      const Locale('en'): strings.english,
                      const Locale('ms'): strings.malay,
                    },
                    selected: settings.locale,
                    onSelected: _resetting ? null : settings.setLocale,
                  ),
                  _SettingsChoices(
                    heading: strings.appearance,
                    helper: strings.appearancePreferenceHelper,
                    values: {
                      ThemeMode.system: strings.systemAppearance,
                      ThemeMode.light: strings.lightAppearance,
                      ThemeMode.dark: strings.darkAppearance,
                    },
                    selected: settings.themeMode,
                    onSelected: _resetting ? null : settings.setThemeMode,
                  ),
                  const AboutSection(),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(48, 48),
                    ),
                    onPressed: _resetting || service.isBusy
                        ? null
                        : _confirmReset,
                    icon: const Icon(Icons.restart_alt),
                    label: Text(
                      _resetting
                          ? strings.serviceResetting
                          : strings.resetSettings,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SettingsChoices<T> extends StatelessWidget {
  const _SettingsChoices({
    required this.heading,
    required this.helper,
    required this.values,
    required this.selected,
    required this.onSelected,
  });

  final String heading;
  final String helper;
  final Map<T, String> values;
  final T selected;
  final ValueChanged<T>? onSelected;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.small,
        children: [
          Semantics(
            header: true,
            child: Text(heading, style: Theme.of(context).textTheme.titleLarge),
          ),
          Text(helper),
          Wrap(
            spacing: AppSpacing.small,
            runSpacing: AppSpacing.extraSmall,
            children: [
              for (final entry in values.entries)
                ChoiceChip(
                  materialTapTargetSize: MaterialTapTargetSize.padded,
                  selected: entry.key == selected,
                  label: Text(entry.value),
                  onSelected: onSelected == null
                      ? null
                      : (_) => onSelected!(entry.key),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
