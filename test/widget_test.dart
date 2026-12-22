import 'package:flutter_test/flutter_test.dart';
import 'package:mgarh/app/app_dependencies.dart';
import 'package:mgarh/app/mg_app.dart';
import 'package:mgarh/core/services/firebase_bootstrap.dart';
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
    bootstrap: const FirebaseBootstrapResult(
      availability: FirebaseAvailability.notConfigured,
      debugMessage: 'Placeholder Firebase options in tests',
    ),
  );
}

void main() {
  testWidgets('placeholder Firebase builds the public home without fake data', (
    tester,
  ) async {
    final dependencies = _dependencies();
    addTearDown(dependencies.dispose);

    await tester.pumpWidget(MgApp(dependencies: dependencies));
    await tester.pumpAndSettle(const Duration(seconds: 1));

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.byType(SplashScreen), findsNothing);
    // The localized setup banner must make the placeholder state obvious.
    expect(find.textContaining('Firebase is not configured'), findsOneWidget);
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
