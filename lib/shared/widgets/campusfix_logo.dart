import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

class CampusFixLogo extends StatelessWidget {
  const CampusFixLogo({super.key, this.size = 64, this.decorative = false})
    : assert(size > 0);

  static const asset = 'assets/branding/campusfix_logo.png';

  final double size;
  final bool decorative;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      asset,
      width: size,
      height: size,
      fit: BoxFit.contain,
      semanticLabel: decorative
          ? null
          : AppLocalizations.of(context)!.logoLabel,
      excludeFromSemantics: decorative,
    );
  }
}
