import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_spacing.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/app_card.dart';
import 'settings_controller.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.settings});

  final SettingsController settings;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return SafeArea(
      top: false,
      bottom: false,
      child: SingleChildScrollView(
        primary: false,
        padding: const EdgeInsets.all(AppSpacing.screenPadding),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListenableBuilder(
              listenable: settings,
              builder: (context, _) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.standard,
                children: [
                  Text(
                    strings.interimSettings,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  _SettingsChoices(
                    heading: strings.language,
                    values: {
                      const Locale('en'): strings.english,
                      const Locale('ms'): strings.malay,
                    },
                    selected: settings.locale,
                    onSelected: settings.setLocale,
                  ),
                  _SettingsChoices(
                    heading: strings.appearance,
                    values: {
                      ThemeMode.system: strings.system,
                      ThemeMode.light: strings.light,
                      ThemeMode.dark: strings.dark,
                    },
                    selected: settings.themeMode,
                    onSelected: settings.setThemeMode,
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
    required this.values,
    required this.selected,
    required this.onSelected,
  });

  final String heading;
  final Map<T, String> values;
  final T selected;
  final ValueChanged<T> onSelected;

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
          Wrap(
            spacing: AppSpacing.small,
            runSpacing: AppSpacing.extraSmall,
            children: [
              for (final entry in values.entries)
                ChoiceChip(
                  selected: entry.key == selected,
                  label: Text(entry.value),
                  onSelected: (_) => onSelected(entry.key),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
