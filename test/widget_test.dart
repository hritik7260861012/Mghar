import 'dart:ui' show Size;

import 'package:flutter_test/flutter_test.dart';
import 'package:mgarh/app/app_dependencies.dart';
import 'package:mgarh/app/mg_app.dart';
import 'package:mgarh/core/services/supabase_bootstrap.dart';
import 'package:mgarh/core/services/preferences_service.dart';
import 'package:mgarh/features/home/home_screen.dart';
import 'package:mgarh/features/onboarding/onboarding_screen.dart';
import 'package:mgarh/features/startup/splash_screen.dart';

AppDependencies _dependencies({bool onboardingCompleted = true}) {
  final preferences = InMemoryPreferencesService(<String, Object>{
    PreferencesKeys.onboardingCompleted: onboardingCompleted,
  });
  return AppDependencies.production(
    preferences: preferences,
    bootstrap: const SupabaseBootstrapResult(
      availability: SupabaseAvailability.notConfigured,
      debugMessage: 'Placeholder Supabase configuration in tests',
    ),
  );
}

void main() {
  testWidgets('placeholder Supabase builds the public home without fake data', (
    tester,
  ) async {
    final dependencies = _dependencies();
    addTearDown(dependencies.dispose);

    await tester.pumpWidget(MgApp(dependencies: dependencies));
    await tester.pumpAndSettle(const Duration(seconds: 1));

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.byType(SplashScreen), findsNothing);
    // The localized setup banner must make the placeholder state obvious.
    expect(find.textContaining('Supabase is not configured'), findsOneWidget);
  });

  testWidgets('wide desktop home layout renders without exceptions', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final dependencies = _dependencies();
    addTearDown(dependencies.dispose);

    await tester.pumpWidget(MgApp(dependencies: dependencies));
    await tester.pumpAndSettle(const Duration(seconds: 1));

    expect(tester.takeException(), isNull);
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.textContaining('Supabase is not configured'), findsOneWidget);
  });

  testWidgets('initialization failure shows a meaningful error banner', (
    tester,
  ) async {
    final dependencies = AppDependencies.production(
      preferences: InMemoryPreferencesService(<String, Object>{
        PreferencesKeys.onboardingCompleted: true,
      }),
      bootstrap: const SupabaseBootstrapResult(
        availability: SupabaseAvailability.failed,
        debugMessage: 'Auth service unreachable',
      ),
    );
    addTearDown(dependencies.dispose);

    await tester.pumpWidget(MgApp(dependencies: dependencies));
    await tester.pumpAndSettle(const Duration(seconds: 1));

    expect(find.textContaining('Supabase could not start'), findsOneWidget);
    expect(find.textContaining('Auth service unreachable'), findsOneWidget);
    expect(find.textContaining('Supabase is not configured'), findsNothing);
  });

  testWidgets('first launch shows onboarding instead of the home page', (
    tester,
  ) async {
    final dependencies = _dependencies(onboardingCompleted: false);
    addTearDown(dependencies.dispose);

    await tester.pumpWidget(MgApp(dependencies: dependencies));
    await tester.pumpAndSettle(const Duration(seconds: 1));

    expect(find.byType(HomeScreen), findsNothing);
    expect(find.byType(OnboardingScreen), findsOneWidget);
  });
}
