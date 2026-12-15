import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/primary_button.dart';
import '../service_config_controller.dart';

class ServiceConfigSection extends StatefulWidget {
  const ServiceConfigSection({super.key, required this.controller});

  final ServiceConfigController controller;

  @override
  State<ServiceConfigSection> createState() => _ServiceConfigSectionState();
}

class _ServiceConfigSectionState extends State<ServiceConfigSection> {
  final _formKey = GlobalKey<FormState>();
  final _confirmationKey = GlobalKey();
  bool _showToken = false;
  bool _attemptedSave = false;
  bool _showConfirmation = false;

  void _onEdit(String _) {
    if (_showConfirmation) setState(() => _showConfirmation = false);
  }

  void _save() {
    final valid = _formKey.currentState!.validate() && widget.controller.save();
    if (valid) FocusScope.of(context).unfocus();
    setState(() {
      _attemptedSave = true;
      _showConfirmation = valid;
      if (valid) _showToken = false;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final target = (valid ? _confirmationKey : _formKey).currentContext;
      if (target != null) {
        Scrollable.ensureVisible(target, alignment: valid ? 0.85 : 0);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final controller = widget.controller;
    final validationMode = _attemptedSave
        ? AutovalidateMode.always
        : AutovalidateMode.disabled;
    return AppCard(
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.standard,
          children: [
            Semantics(
              header: true,
              child: Text(
                strings.serviceConfiguration,
                style: theme.textTheme.titleLarge,
              ),
            ),
            ValueListenableBuilder(
              valueListenable: controller.baseUrl,
              child: AppTextField(
                key: const ValueKey('baseUrl'),
                controller: controller.baseUrl,
                label: strings.serviceBaseUrl,
                hint: strings.serviceBaseUrlExample,
                helperText: strings.serviceBaseUrlHelper,
                prefixIcon: Icons.link,
                keyboardType: TextInputType.url,
                textInputAction: TextInputAction.next,
                autovalidateMode: validationMode,
                validator: (value) =>
                    switch (ServiceConfigController.baseUrlIssue(value ?? '')) {
                      ServiceUrlIssue.required =>
                        strings.serviceBaseUrlRequired,
                      ServiceUrlIssue.invalid => strings.serviceBaseUrlInvalid,
                      ServiceUrlIssue.fullEndpoint =>
                        strings.serviceBaseUrlEndpoint,
                      null => null,
                    },
                onChanged: _onEdit,
              ),
              builder: (context, _, field) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.small,
                children: [
                  field!,
                  if (controller.draftUsesHttp)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: AppSpacing.small,
                      children: [
                        Icon(
                          Icons.warning_amber_outlined,
                          color: theme.brightness == Brightness.dark
                              ? AppColors.darkWarning
                              : AppColors.warning,
                        ),
                        Expanded(child: Text(strings.httpServiceWarning)),
                      ],
                    ),
                ],
              ),
            ),
            AppTextField(
              key: const ValueKey('apiToken'),
              controller: controller.apiToken,
              label: strings.apiToken,
              helperText: strings.apiTokenHelper,
              prefixIcon: Icons.key_outlined,
              sensitive: true,
              obscureText: !_showToken,
              keyboardType: TextInputType.visiblePassword,
              textInputAction: TextInputAction.next,
              autovalidateMode: validationMode,
              validator: (value) =>
                  switch (ServiceConfigController.tokenIssue(value ?? '')) {
                    ApiTokenIssue.required => strings.apiTokenRequired,
                    ApiTokenIssue.invalid => strings.apiTokenInvalid,
                    null => null,
                  },
              suffixIcon: IconButton(
                tooltip: _showToken
                    ? strings.hideApiToken
                    : strings.showApiToken,
                onPressed: () => setState(() => _showToken = !_showToken),
                icon: Icon(
                  _showToken
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                ),
              ),
              onChanged: _onEdit,
            ),
            AppTextField(
              key: const ValueKey('modelId'),
              controller: controller.modelId,
              label: strings.modelIdentifier,
              hint: strings.modelIdentifierExample,
              helperText: strings.modelIdentifierHelper,
              prefixIcon: Icons.memory_outlined,
              textInputAction: TextInputAction.done,
              autovalidateMode: validationMode,
              validator: (value) => value == null || value.trim().isEmpty
                  ? strings.modelIdentifierRequired
                  : null,
              onChanged: _onEdit,
            ),
            PrimaryButton(
              label: strings.saveSettings,
              icon: Icons.save_outlined,
              onPressed: _save,
            ),
            if (_showConfirmation)
              Semantics(
                key: _confirmationKey,
                liveRegion: true,
                child: Text(strings.serviceConfigurationSaved),
              ),
          ],
        ),
      ),
    );
  }
}
