import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/app_card.dart';

class ReviewStatusCard extends StatelessWidget {
  const ReviewStatusCard({super.key, required this.needsReview});

  final bool needsReview;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final accent = needsReview
        ? (dark ? AppColors.darkWarning : AppColors.warning)
        : (dark ? AppColors.darkSuccess : AppColors.success);
    return Semantics(
      liveRegion: true,
      child: AppCard(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.medium,
          children: [
            Icon(
              needsReview
                  ? Icons.warning_amber_outlined
                  : Icons.check_circle_outline,
              color: accent,
              size: 28,
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.extraSmall,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      needsReview
                          ? strings.manualReviewRequired
                          : strings.analysisComplete,
                      style: theme.textTheme.headlineSmall,
                    ),
                  ),
                  Text(
                    needsReview
                        ? strings.manualReviewExplanation
                        : strings.manualReviewNotRequired,
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
