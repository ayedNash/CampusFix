import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_spacing.dart';

class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.showBorder = true,
    this.color,
  });

  final Widget child;
  final bool showBorder;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
      side: showBorder
          ? BorderSide(color: theme.colorScheme.outlineVariant)
          : BorderSide.none,
    );
    return Card(
      color: color,
      shape: shape,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.standard),
        child: child,
      ),
    );
  }
}
