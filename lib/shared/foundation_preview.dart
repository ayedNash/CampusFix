import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../features/settings/settings_controller.dart';
import '../l10n/app_localizations.dart';
import 'widgets/app_card.dart';
import 'widgets/app_text_field.dart';
import 'widgets/primary_button.dart';

class FoundationPreview extends StatefulWidget {
  const FoundationPreview({super.key, required this.settings});

  final SettingsController settings;

  @override
  State<FoundationPreview> createState() => _FoundationPreviewState();
}

class _FoundationPreviewState extends State<FoundationPreview> {
  final _form = GlobalKey<FormState>();
  final _location = TextEditingController();
  final _fault = TextEditingController();
  bool _submitted = false;
  bool _valid = false;

  @override
  void dispose() {
    _location.dispose();
    _fault.dispose();
    super.dispose();
  }

  String? _requiredText(String? value, String message) {
    return value == null || value.trim().isEmpty ? message : null;
  }

  void _validate() {
    final valid = _form.currentState!.validate();
    if (valid) FocusScope.of(context).unfocus();
    setState(() {
      _submitted = true;
      _valid = valid;
    });
  }

  void _clearResult(String _) {
    if (_valid) setState(() => _valid = false);
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(title: Text(strings.appName)),
      body: SafeArea(
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.all(AppSpacing.screenPadding),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.section,
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer,
                      borderRadius: BorderRadius.circular(
                        AppSpacing.cardRadius,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.screenPadding),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: AppSpacing.small,
                        children: [
                          Icon(
                            Icons.handyman_outlined,
                            color: scheme.onPrimaryContainer,
                          ),
                          Text(
                            strings.welcome,
                            style: theme.textTheme.displaySmall?.copyWith(
                              color: scheme.onPrimaryContainer,
                            ),
                          ),
                          Text(
                            strings.tagline,
                            style: TextStyle(color: scheme.onPrimaryContainer),
                          ),
                          Text(
                            strings.previewTitle,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onPrimaryContainer,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  ListenableBuilder(
                    listenable: widget.settings,
                    builder: (context, _) => AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: AppSpacing.standard,
                        children: [
                          _choices(strings.language, widget.settings.locale, {
                            const Locale('en'): strings.english,
                            const Locale('ms'): strings.malay,
                          }, widget.settings.setLocale),
                          _choices(
                            strings.appearance,
                            widget.settings.themeMode,
                            {
                              ThemeMode.system: strings.system,
                              ThemeMode.light: strings.light,
                              ThemeMode.dark: strings.dark,
                            },
                            widget.settings.setThemeMode,
                          ),
                        ],
                      ),
                    ),
                  ),
                  AppCard(
                    child: Form(
                      key: _form,
                      autovalidateMode: _submitted
                          ? AutovalidateMode.always
                          : AutovalidateMode.disabled,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: AppSpacing.standard,
                        children: [
                          Text(
                            strings.sampleInputs,
                            style: theme.textTheme.headlineSmall,
                          ),
                          AppTextField(
                            controller: _location,
                            label: strings.campusLocation,
                            hint: strings.locationHint,
                            prefixIcon: Icons.location_on_outlined,
                            textInputAction: TextInputAction.next,
                            validator: (value) =>
                                _requiredText(value, strings.locationRequired),
                            onChanged: _clearResult,
                          ),
                          AppTextField(
                            controller: _fault,
                            label: strings.faultDescription,
                            hint: strings.faultHint,
                            prefixIcon: Icons.notes,
                            keyboardType: TextInputType.multiline,
                            maxLines: 3,
                            validator: (value) =>
                                _requiredText(value, strings.faultRequired),
                            onChanged: _clearResult,
                          ),
                          PrimaryButton(
                            label: strings.validateSample,
                            onPressed: _validate,
                            icon: Icons.check,
                          ),
                          if (_valid)
                            Semantics(
                              liveRegion: true,
                              child: Text(strings.previewSuccess),
                            ),
                        ],
                      ),
                    ),
                  ),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: AppSpacing.medium,
                      children: [
                        Text(
                          strings.statusIndicators,
                          style: theme.textTheme.titleLarge,
                        ),
                        Wrap(
                          spacing: AppSpacing.standard,
                          runSpacing: AppSpacing.small,
                          children: [
                            _indicator(
                              Icons.check_circle_outline,
                              strings.success,
                              dark ? AppColors.darkSuccess : AppColors.success,
                            ),
                            _indicator(
                              Icons.warning_amber_rounded,
                              strings.warning,
                              dark ? AppColors.darkWarning : AppColors.warning,
                            ),
                            _indicator(
                              Icons.error_outline,
                              strings.error,
                              scheme.error,
                            ),
                            _indicator(
                              Icons.info_outline,
                              strings.information,
                              dark
                                  ? AppColors.darkInformation
                                  : AppColors.information,
                            ),
                          ],
                        ),
                      ],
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

  Widget _choices<T>(
    String label,
    T current,
    Map<T, String> options,
    ValueChanged<T> select,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(label, style: Theme.of(context).textTheme.titleLarge),
        ),
        const SizedBox(height: AppSpacing.extraSmall),
        Wrap(
          spacing: AppSpacing.small,
          children: [
            for (final option in options.entries)
              ChoiceChip(
                label: Text(option.value),
                selected: option.key == current,
                onSelected: (_) => select(option.key),
              ),
          ],
        ),
      ],
    );
  }

  Widget _indicator(IconData icon, String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color),
        const SizedBox(width: AppSpacing.small),
        Flexible(child: Text(label)),
      ],
    );
  }
}
