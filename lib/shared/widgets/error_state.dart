import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_spacing.dart';
import 'app_card.dart';

class ErrorState extends StatelessWidget {
  const ErrorState({
    super.key,
    required this.icon,
    required this.heading,
    required this.description,
    required this.detail,
  });

  final IconData icon;
  final String heading;
  final String description;
  final String detail;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      liveRegion: true,
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.medium,
          children: [
            Icon(icon, size: 32, color: theme.colorScheme.error),
            Semantics(
              header: true,
              child: Text(heading, style: theme.textTheme.headlineSmall),
            ),
            Text(description, style: theme.textTheme.bodyLarge),
            Text(
              detail,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
