import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_spacing.dart';
import '../../l10n/app_localizations.dart';
import '../../models/enums/triage_language.dart';
import '../../models/fault_report.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/app_text_field.dart';
import '../../shared/widgets/primary_button.dart';
import '../triage/preview/triage_preview_flow.dart';
import '../triage/triage_controller.dart';
import '../triage/triage_state.dart';
import 'widgets/report_analysis_feedback.dart';
import 'widgets/reporting_tips.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({
    super.key,
    required this.triage,
    required this.showMockAnalysis,
    required this.onHome,
    required this.onOpenSettings,
  });

  final TriageController triage;
  final bool showMockAnalysis;
  final VoidCallback onHome;
  final VoidCallback onOpenSettings;

  static TriageLanguage summaryLanguageFor(Locale locale) =>
      locale.languageCode == 'ms'
      ? TriageLanguage.malay
      : TriageLanguage.english;

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  final _formKey = GlobalKey<FormState>();
  final _feedbackKey = GlobalKey();
  final _location = TextEditingController();
  final _report = TextEditingController();
  final _locationFocus = FocusNode();
  final _reportFocus = FocusNode();
  late final _draft = Listenable.merge([_location, _report]);

  bool _attemptedAnalysis = false;
  bool _previewOpen = false;

  @override
  void dispose() {
    _locationFocus.dispose();
    _reportFocus.dispose();
    _location.dispose();
    _report.dispose();
    super.dispose();
  }

  String? _requiredText(String? value, String error) =>
      value == null || value.trim().isEmpty ? error : null;

  void _onEdit(String _) {
    widget.triage.reset();
  }

  void _showAfterLayout(BuildContext? Function() targetContext) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final target = targetContext();
      if (target != null) Scrollable.ensureVisible(target, alignment: 0.15);
    });
  }

  Future<void> _analyze() async {
    if (widget.triage.state.isLoading) return;
    if (!_attemptedAnalysis) setState(() => _attemptedAnalysis = true);
    if (!_formKey.currentState!.validate()) {
      final firstInvalid = _location.text.trim().isEmpty
          ? _locationFocus
          : _reportFocus;
      firstInvalid.requestFocus();
      _showAfterLayout(() => firstInvalid.context);
      return;
    }

    final report = FaultReport(location: _location.text, report: _report.text);
    final language = ReportScreen.summaryLanguageFor(
      Localizations.localeOf(context),
    );
    FocusScope.of(context).unfocus();
    _showAfterLayout(() => _feedbackKey.currentContext);
    await widget.triage.analyze(report, language: language);
  }

  Future<void> _confirmClear() async {
    if (widget.triage.state.isLoading ||
        ModalRoute.of(context)?.isCurrent != true) {
      return;
    }
    final strings = AppLocalizations.of(context)!;
    final clear = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: Text(strings.clearReportTitle),
        content: Text(strings.clearReportMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(strings.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(strings.clear),
          ),
        ],
      ),
    );

    if (!mounted || clear != true || widget.triage.state.isLoading) return;
    FocusScope.of(context).unfocus();
    _formKey.currentState!.reset();
    _location.clear();
    _report.clear();
    widget.triage.reset();
    setState(() => _attemptedAnalysis = false);
  }

  Future<void> _openPreview() async {
    if (_previewOpen ||
        !_canPreview(widget.triage.state) ||
        ModalRoute.of(context)?.isCurrent != true) {
      return;
    }
    _previewOpen = true;
    final route = MaterialPageRoute<TriagePreviewExit>(
      builder: (_) => const TriagePreviewFlow(),
    );
    final TriagePreviewExit? exit;
    try {
      exit = await Navigator.of(context).push(route);
      await route.completed;
    } finally {
      _previewOpen = false;
    }
    if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
    switch (exit) {
      case TriagePreviewExit.home:
        widget.onHome();
      case TriagePreviewExit.settings:
        widget.onOpenSettings();
      case TriagePreviewExit.newReport:
        await _confirmClear();
      case null:
        break;
    }
  }

  bool _canPreview(TriageState state) =>
      kDebugMode && !state.isLoading && state.status != TriageStatus.idle;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.triage,
    builder: (context, _) => _buildForm(context, widget.triage.state),
  );

  Widget _buildForm(BuildContext context, TriageState state) {
    final strings = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final autovalidateMode = _attemptedAnalysis
        ? AutovalidateMode.always
        : AutovalidateMode.disabled;

    return SafeArea(
      top: false,
      bottom: false,
      child: SingleChildScrollView(
        primary: false,
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.all(AppSpacing.screenPadding),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.section,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppSpacing.small,
                  children: [
                    Text(
                      strings.newFaultReport,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                      ),
                    ),
                    Semantics(
                      header: true,
                      child: Text(
                        strings.reportHeading,
                        style: theme.textTheme.displaySmall,
                      ),
                    ),
                    Text(
                      strings.reportInstructions,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                if (widget.showMockAnalysis)
                  AppCard(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: AppSpacing.medium,
                      children: [
                        Icon(
                          Icons.info_outline,
                          color: theme.colorScheme.primary,
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: AppSpacing.extraSmall,
                            children: [
                              Text(
                                strings.mockAnalysisMode,
                                style: theme.textTheme.titleMedium,
                              ),
                              Text(strings.mockAnalysisDescription),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                AppCard(
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: AppSpacing.standard,
                      children: [
                        AppTextField(
                          key: const ValueKey('location'),
                          enabled: !state.isLoading,
                          controller: _location,
                          focusNode: _locationFocus,
                          label: strings.campusLocation,
                          hint: strings.reportLocationHint,
                          helperText: strings.reportLocationHelper,
                          prefixIcon: Icons.location_on_outlined,
                          textInputAction: TextInputAction.next,
                          autovalidateMode: autovalidateMode,
                          validator: (value) => _requiredText(
                            value,
                            strings.reportLocationRequired,
                          ),
                          onChanged: _onEdit,
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: AppSpacing.extraSmall,
                          children: [
                            AppTextField(
                              key: const ValueKey('report'),
                              enabled: !state.isLoading,
                              controller: _report,
                              focusNode: _reportFocus,
                              label: strings.faultDescription,
                              hint: strings.reportDescriptionHint,
                              helperText: strings.reportDescriptionHelper,
                              keyboardType: TextInputType.multiline,
                              textInputAction: TextInputAction.newline,
                              maxLines: 5,
                              autovalidateMode: autovalidateMode,
                              validator: (value) => _requiredText(
                                value,
                                strings.reportDescriptionRequired,
                              ),
                              onChanged: _onEdit,
                            ),
                            ValueListenableBuilder(
                              valueListenable: _report,
                              builder: (context, value, _) => Text(
                                strings.reportCharacterCount(
                                  value.text.characters.length,
                                ),
                                textAlign: TextAlign.end,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const ReportingTips(),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppSpacing.medium,
                  children: [
                    PrimaryButton(
                      label: state.isLoading
                          ? strings.analyzingReport
                          : strings.analyzeReport,
                      icon: Icons.fact_check_outlined,
                      onPressed: state.isLoading ? null : _analyze,
                    ),
                    ListenableBuilder(
                      listenable: _draft,
                      builder: (context, _) => OutlinedButton.icon(
                        onPressed:
                            state.isLoading ||
                                (_location.text.isEmpty && _report.text.isEmpty)
                            ? null
                            : _confirmClear,
                        icon: const Icon(Icons.delete_outline),
                        label: Text(
                          strings.clearReport,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  ],
                ),
                if (state.status != TriageStatus.idle)
                  ReportAnalysisFeedback(
                    key: _feedbackKey,
                    state: state,
                    showMockAnalysis: widget.showMockAnalysis,
                    onCancel: widget.triage.cancel,
                    onRetry: widget.triage.canRetry
                        ? widget.triage.retry
                        : null,
                    onOpenSettings: widget.onOpenSettings,
                  ),
                if (_canPreview(state))
                  OutlinedButton.icon(
                    onPressed: _openPreview,
                    icon: const Icon(Icons.preview_outlined),
                    label: Text(
                      strings.openTriagePreview,
                      textAlign: TextAlign.center,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
