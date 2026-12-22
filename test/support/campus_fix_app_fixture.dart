import 'package:campus_fix/app/app.dart';
import 'package:campus_fix/services/mock_triage_service.dart';
import 'package:campus_fix/services/triage_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_service_config_storage.dart';

CampusFixApp campusFixAppFixture({
  ValueListenable<bool>? startupReady,
  TriageService? triageService,
  bool showMockAnalysis = true,
}) => CampusFixApp(
  startupReady: startupReady,
  triageService: triageService ?? MockTriageService(),
  showMockAnalysis: showMockAnalysis,
  serviceConfigRepository: FakeServiceConfigStorage().repository(),
);

Future<void> pumpCampusFixApp(
  WidgetTester tester, {
  TriageService? triageService,
  bool showMockAnalysis = true,
}) async {
  await tester.pumpWidget(
    campusFixAppFixture(
      triageService: triageService,
      showMockAnalysis: showMockAnalysis,
    ),
  );
  await tester.pumpAndSettle();
}
