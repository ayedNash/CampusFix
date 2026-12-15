import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'services/preferences_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(CampusFixApp(preferences: PreferencesService()));
}
