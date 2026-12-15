import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/app_card.dart';
import '../service_config_controller.dart';

class ConnectionStatusCard extends StatelessWidget {
  const ConnectionStatusCard({super.key, required this.controller});

  final ServiceConfigController controller;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.medium,
        children: [
          Semantics(
            header: true,
            child: Text(
              strings.connectionStatus,
              style: theme.textTheme.titleLarge,
            ),
          ),
          ListenableBuilder(
            listenable: controller,
            builder: (context, _) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.small,
              children: [
                Semantics(
                  liveRegion: true,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: AppSpacing.small,
                    children: [
                      Icon(
                        controller.saved == null
                            ? Icons.settings_outlined
                            : Icons.info_outline,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      Expanded(
                        child: Text(
                          controller.saved == null
                              ? strings.notConfigured
                              : strings.configuredNotTested,
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                    ],
                  ),
                ),
                if (controller.hasUnsavedChanges)
                  Text(
                    strings.unsavedServiceChanges,
                    style: theme.textTheme.bodyMedium,
                  ),
              ],
            ),
          ),
          OutlinedButton.icon(
            onPressed: null,
            icon: const Icon(Icons.lan_outlined),
            label: Text(strings.testConnection, textAlign: TextAlign.center),
          ),
          Text(
            strings.testConnectionUnavailable,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
