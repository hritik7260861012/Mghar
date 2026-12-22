import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_scope.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/navigation/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../shared/layout/public_scaffold.dart';
import '../../shared/widgets/mg_button.dart';
import '../../shared/widgets/mg_logo.dart';

/// Four-step introduction. Completing or skipping it stores a local flag only;
/// it does not create any account.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _index = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final pages = <_OnboardingPage>[
      _OnboardingPage(
        icon: Icons.travel_explore,
        title: l10n.onboardingOneTitle,
        body: l10n.onboardingOneBody,
      ),
      _OnboardingPage(
        icon: Icons.verified_user_outlined,
        title: l10n.onboardingTwoTitle,
        body: l10n.onboardingTwoBody,
      ),
      _OnboardingPage(
        icon: Icons.contact_phone_outlined,
        title: l10n.onboardingThreeTitle,
        body: l10n.onboardingThreeBody,
      ),
      _OnboardingPage(
        icon: Icons.home_work_outlined,
        title: l10n.onboardingFourTitle,
        body: l10n.onboardingFourBody,
      ),
    ];
    final isLast = _index == pages.length - 1;
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= Breakpoints.tablet;

    return PublicScaffold(
      currentPath: AppRoutes.onboarding,
      showFooter: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: <Widget>[
              const MgLogo(size: 32),
              const Spacer(),
              TextButton(onPressed: _finish, child: Text(l10n.actionSkip)),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          SizedBox(
            height: isWide ? 420 : 380,
            child: PageView.builder(
              controller: _controller,
              itemCount: pages.length,
              onPageChanged: (value) => setState(() => _index = value),
              itemBuilder: (context, index) {
                final page = pages[index];
                return Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xs,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Container(
                        width: 82,
                        height: 82,
                        decoration: BoxDecoration(
                          gradient: AppColors.heroGradient,
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusXl,
                          ),
                        ),
                        child: Icon(page.icon, color: Colors.white, size: 38),
                      ),
                      const Spacer(),
                      Text(
                        '${index + 1}/${pages.length}',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(page.title, style: theme.textTheme.headlineMedium),
                      const SizedBox(height: AppSpacing.md),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 560),
                        child: Text(
                          page.body,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                            height: 1.55,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Row(
            children: <Widget>[
              ...List<Widget>.generate(
                pages.length,
                (index) => AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: index == _index ? 26 : 8,
                  height: 8,
                  margin: const EdgeInsets.only(right: 6),
                  decoration: BoxDecoration(
                    color: index == _index
                        ? AppColors.brandBlue
                        : theme.colorScheme.outlineVariant,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const Spacer(),
              MgButton(
                label: isLast ? l10n.actionGetStarted : l10n.actionContinue,
                icon: isLast ? Icons.check : Icons.arrow_forward,
                onPressed: isLast
                    ? _finish
                    : () => _controller.nextPage(
                        duration: const Duration(milliseconds: 260),
                        curve: Curves.easeOut,
                      ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xxl),
        ],
      ),
    );
  }

  Future<void> _finish() async {
    await context.deps.settings.completeOnboarding();
    if (mounted) context.go(AppRoutes.home);
  }
}

class _OnboardingPage {
  const _OnboardingPage({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;
}
