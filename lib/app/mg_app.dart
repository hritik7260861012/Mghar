import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter/gestures.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    hide GlobalCupertinoLocalizations, GlobalMaterialLocalizations;
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/localization/app_localizations.dart';
import '../core/theme/app_theme.dart';
import 'app_dependencies.dart';
import 'app_scope.dart';
import 'router.dart';

class MgApp extends StatefulWidget {
  const MgApp({super.key, required this.dependencies});

  final AppDependencies dependencies;

  @override
  State<MgApp> createState() => _MgAppState();
}

class _MgAppState extends State<MgApp> {
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    widget.dependencies.auth.start();
    _router = createRouter(widget.dependencies);
  }

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dependencies = widget.dependencies;
    return AppScope(
      dependencies: dependencies,
      child: ListenableBuilder(
        listenable: dependencies.settings,
        builder: (context, _) {
          final settings = dependencies.settings;
          return MaterialApp.router(
            routerConfig: _router,
            debugShowCheckedModeBanner: false,
            onGenerateTitle: (context) => context.l10n.appName,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: settings.themeMode,
            locale: settings.locale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: <LocalizationsDelegate<dynamic>>[
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            scrollBehavior: const MaterialScrollBehavior().copyWith(
              dragDevices: PointerDeviceKind.values.toSet(),
            ),
          );
        },
      ),
    );
  }
}
