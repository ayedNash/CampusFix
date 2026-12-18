import 'dart:convert';
import 'dart:io';

import 'package:campus_fix/models/enums/triage_language.dart';
import 'package:campus_fix/services/mock_triage_service.dart';

import 'triage_evaluation.dart';

Future<void> main() async {
  final cases = loadClassificationCases();
  final service = MockTriageService();
  final rows = [
    for (final fixture in cases)
      for (final language in TriageLanguage.values)
        await evaluate(fixture, language, service),
  ];
  final proposals = [
    for (final fixture in cases)
      if (fixture.proposal != null)
        await evaluate(
          fixture,
          TriageLanguage.english,
          service,
          useProposal: true,
        ),
  ];
  stdout.writeln(
    const JsonEncoder.withIndent('  ').convert({
      'fixture_version': 1,
      'evaluations': rows,
      'proposal_audit': proposals,
    }),
  );
}
