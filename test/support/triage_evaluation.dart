import 'dart:convert';
import 'dart:io';

import 'package:campus_fix/core/parsing/triage_response_parser.dart';
import 'package:campus_fix/core/parsing/triage_result_serializer.dart';
import 'package:campus_fix/models/contracts/triage_contract.dart';
import 'package:campus_fix/models/enums/fault_category.dart';
import 'package:campus_fix/models/enums/fault_priority.dart';
import 'package:campus_fix/models/enums/triage_language.dart';
import 'package:campus_fix/models/fault_report.dart';
import 'package:campus_fix/models/triage_result.dart';
import 'package:campus_fix/services/mock_triage_service.dart';
import 'package:campus_fix/services/triage_service_exception.dart';

typedef EvaluationCase = ({
  String id,
  String language,
  FaultReport report,
  Map<String, Object?> expected,
  String? group,
  String? proposal,
});

List<EvaluationCase> loadClassificationCases() {
  final data = jsonDecode(
    File('test/fixtures/triage/classification_cases.json').readAsStringSync(),
  );
  if (data is! Map<String, dynamic> ||
      data['version'] != 1 ||
      !_textList(data['summary_criteria']) ||
      data['cases'] is! List) {
    throw StateError('Invalid classification dataset envelope.');
  }

  final cases = <EvaluationCase>[];
  var previousId = '';
  for (final (index, item) in (data['cases'] as List).indexed) {
    Never invalid() => throw StateError('Invalid fixture at index $index.');
    if (item is! Map<String, dynamic>) invalid();
    final id = item['id'];
    final language = item['language'];
    final location = item['location'];
    final description = item['report'];
    final expected = item['expected'];
    final group = item['equivalence_group'];
    final proposal = item['proposal'];
    if (id is! String ||
        !RegExp(r'^(EN|BM|MX)\d{2}$').hasMatch(id) ||
        id.compareTo(previousId) <= 0 ||
        language is! String ||
        !const {'en', 'ms', 'mixed'}.contains(language) ||
        location is! String ||
        location.trim().isEmpty ||
        description is! String ||
        description.trim().isEmpty ||
        !_text(item['rationale']) ||
        !_textList(item['tags']) ||
        (group != null && (group is! String || group.trim().isEmpty)) ||
        (proposal != null &&
            (proposal is! String || proposal.trim().isEmpty)) ||
        expected is! Map<String, dynamic> ||
        expected.length != 4 ||
        !expected.containsKey('assigned_unit')) {
      invalid();
    }
    final category = expected['category'];
    final priority = expected['priority'];
    final unit = expected['assigned_unit'];
    final review = expected['needs_review'];
    if (category is! String ||
        !FaultCategory.values.any((value) => value.name == category) ||
        priority is! String ||
        !FaultPriority.values.any((value) => value.name == priority) ||
        (unit != null && unit is! String) ||
        review is! bool) {
      invalid();
    }
    if (!TriageContract.isValid(
      TriageResult(
        category: FaultCategory.values.byName(category),
        priority: FaultPriority.values.byName(priority),
        assignedUnit: unit as String?,
        summary: 'Fixture validation.',
        needsReview: review,
      ),
    )) {
      invalid();
    }
    previousId = id;
    cases.add((
      id: id,
      language: language,
      report: FaultReport(location: location, report: description),
      expected: Map.unmodifiable(expected),
      group: group,
      proposal: proposal,
    ));
  }
  return List.unmodifiable(cases);
}

bool _text(Object? value) => value is String && value.trim().isNotEmpty;
bool _textList(Object? value) =>
    value is List && value.isNotEmpty && value.every(_text);

Map<String, Object?> classificationOf(TriageResult result) => {
  'category': result.category.name,
  'priority': result.priority.name,
  'assigned_unit': result.assignedUnit,
  'needs_review': result.needsReview,
};

Future<Map<String, Object?>> evaluate(
  EvaluationCase fixture,
  TriageLanguage language,
  MockTriageService service, {
  bool useProposal = false,
}) async {
  final report = useProposal
      ? FaultReport(
          location: fixture.report.location,
          report: fixture.proposal!,
        )
      : fixture.report;
  final expected = fixture.expected;
  final row = <String, Object?>{
    'id': fixture.id,
    'summary_language': language.name,
    'expected': expected,
  };
  try {
    final result = await service.analyze(report, language: language);
    final actual = classificationOf(result);
    final json = TriageResultSerializer.encode(result);
    final parsed = TriageResponseParser.parse(json);
    final fields = jsonDecode(json) as Map<String, dynamic>;
    final structured =
        TriageContract.isValid(result) &&
        fields.length == 5 &&
        actual.entries.every(
          (entry) =>
              fields.containsKey(entry.key) && fields[entry.key] == entry.value,
        ) &&
        fields['summary'] is String &&
        (fields['summary'] as String).trim().isNotEmpty &&
        TriageResultSerializer.encode(parsed) == json;
    final template = language == TriageLanguage.english
        ? 'Fault reported at'
        : 'Kerosakan dilaporkan di';
    final summary =
        result.summary == '$template ${report.location}: "${report.report}"';
    return {
      ...row,
      'actual': actual,
      'structured_valid': structured,
      'summary_template_preserved': summary,
      'passed':
          structured &&
          summary &&
          expected.entries.every((entry) => actual[entry.key] == entry.value),
    };
  } on TriageServiceException catch (error) {
    return {
      ...row,
      'actual': null,
      'structured_valid': false,
      'summary_template_preserved': false,
      'failure': error.failure.name,
      'passed': false,
    };
  }
}
