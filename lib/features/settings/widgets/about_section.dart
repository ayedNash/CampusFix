import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/campusfix_logo.dart';

class AboutSection extends StatelessWidget {
  const AboutSection({super.key});

  // Flutter supplies the build values from pubspec.yaml. The defaults cover
  // widget tests and runners that do not supply Flutter's build defines.
  static const _version = String.fromEnvironment(
    'FLUTTER_BUILD_NAME',
    defaultValue: '1.0.0',
  );
  static const _buildNumber = String.fromEnvironment(
    'FLUTTER_BUILD_NUMBER',
    defaultValue: '1',
  );

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.medium,
        children: [
          Semantics(
            header: true,
            child: Text(
              strings.aboutCampusFix,
              style: theme.textTheme.titleLarge,
            ),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.medium,
            children: [
              const CampusFixLogo(size: 48, decorative: true),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppSpacing.extraSmall,
                  children: [
                    Text(strings.appName, style: theme.textTheme.titleMedium),
                    Text(strings.tagline),
                    Text(strings.applicationVersion(_version, _buildNumber)),
                  ],
                ),
              ),
            ],
          ),
          Text(strings.campusFixCourse),
          Text(strings.campusFixProject),
          Text(strings.aboutCampusFixDescription),
          Text(strings.campusFixDevelopmentPreview),
          Text(
            strings.routingDisclaimer,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
