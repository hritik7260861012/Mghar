import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app_dependencies.dart';
import 'app/mg_app.dart';
import 'core/services/app_check_service.dart';
import 'core/services/preferences_service.dart';
import 'core/services/supabase_bootstrap.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final preferences = SharedPreferencesService(
    await SharedPreferences.getInstance(),
  );

  final bootstrap = await SupabaseBootstrap.initialize(
    appCheck: const AppCheckService(),
  );

  final dependencies = AppDependencies.production(
    preferences: preferences,
    bootstrap: bootstrap,
  );

  runApp(MgApp(dependencies: dependencies));
}
