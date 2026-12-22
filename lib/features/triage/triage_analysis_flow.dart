import 'package:material_ui/material_ui.dart';

import '../../models/enums/fault_category.dart';
import '../../models/enums/fault_priority.dart';
import '../../shared/widgets/priority_indicator.dart';
import '../report/widgets/clear_report_dialog.dart';
import 'processing_screen.dart';
import 'result_screen.dart';
import 'triage_controller.dart';
import 'triage_error_screen.dart';
import 'triage_state.dart';
import 'widgets/category_indicator.dart';

enum TriageAnalysisExit { home, settings, newReport }

/// One route for the current submission and all of its retries.
class TriageAnalysisFlow extends StatefulWidget {
  const TriageAnalysisFlow({
    super.key,
    required this.triage,
    required this.location,
    required this.showMockAnalysis,
  });

  final TriageController triage;
  final String location;
  final bool showMockAnalysis;

  @override
  State<TriageAnalysisFlow> createState() => _TriageAnalysisFlowState();
}

class _TriageAnalysisFlowState extends State<TriageAnalysisFlow> {
  bool _closing = false;
  bool _confirmingClear = false;

  @override
  void initState() {
    super.initState();
    widget.triage.addListener(_resolveInactiveState);
    _resolveInactiveState();
  }

  @override
  void dispose() {
    widget.triage.removeListener(_resolveInactiveState);
    super.dispose();
  }

  bool get _inactive => switch (widget.triage.state.status) {
    TriageStatus.idle || TriageStatus.cancelled => true,
    _ => false,
  };

  void _resolveInactiveState() {
    if (!_inactive || _closing) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _inactive) _close();
    });
  }

  void _close([TriageAnalysisExit? exit]) {
    if (_closing || ModalRoute.of(context)?.isCurrent != true) return;
    _closing = true;
    Navigator.of(context).pop(exit);
  }

  void _retry() {
    if (_closing || !widget.triage.canRetry) return;
    widget.triage.retry();
  }

  Future<void> _newReport() async {
    if (_closing || _confirmingClear) return;
    _confirmingClear = true;
    final clear = await confirmClearReport(context);
    if (!mounted) return;
    _confirmingClear = false;
    if (clear == true) {
      _close(TriageAnalysisExit.newReport);
    } else if (_inactive) {
      _close();
    }
  }

  @override
  Widget build(BuildContext context) => PopScope<TriageAnalysisExit>(
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) return;
      _closing = true;
      if (widget.triage.state.isLoading) widget.triage.cancel();
    },
    child: ListenableBuilder(
      listenable: widget.triage,
      builder: (context, _) {
        final state = widget.triage.state;
        return switch (state.status) {
          TriageStatus.loading => ProcessingScreen(
            showMockAnalysis: widget.showMockAnalysis,
            onCancel: _close,
          ),
          TriageStatus.success => _result(state),
          TriageStatus.failure => TriageErrorScreen(
            error: state.failure!,
            showMockAnalysis: widget.showMockAnalysis,
            onRetry: widget.triage.canRetry ? _retry : null,
            onEditReport: _close,
            onOpenSettings: () => _close(TriageAnalysisExit.settings),
          ),
          TriageStatus.idle ||
          TriageStatus.cancelled => const SizedBox.shrink(),
        };
      },
    ),
  );

  Widget _result(TriageState state) {
    final result = state.result!;
    return ResultScreen(
      location: widget.location,
      category: switch (result.category) {
        FaultCategory.electrical => TriageCategory.electrical,
        FaultCategory.plumbing => TriageCategory.plumbing,
        FaultCategory.facilities => TriageCategory.facilities,
        FaultCategory.unknown => TriageCategory.unknown,
      },
      priority: switch (result.priority) {
        FaultPriority.low => TriagePriority.low,
        FaultPriority.medium => TriagePriority.medium,
        FaultPriority.high => TriagePriority.high,
        FaultPriority.unknown => TriagePriority.unknown,
      },
      assignedUnit: result.assignedUnit,
      summary: result.summary,
      needsReview: result.needsReview,
      elapsed: state.elapsed,
      showMockAnalysis: widget.showMockAnalysis,
      showBothReportActions: true,
      onEditReport: _close,
      onNewReport: _newReport,
      onHome: () => _close(TriageAnalysisExit.home),
    );
  }
}
