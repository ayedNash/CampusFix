import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_spacing.dart';

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      onPressed: onPressed,
      style: const ButtonStyle(
        minimumSize: WidgetStatePropertyAll(
          Size(AppSpacing.touchTarget, AppSpacing.primaryButtonHeight),
        ),
      ),
      icon: icon == null ? null : Icon(icon),
      label: Text(label, textAlign: TextAlign.center),
    );
  }
}
