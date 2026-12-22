import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/localization/app_localizations.dart';
import '../../core/navigation/app_routes.dart';
import '../../core/theme/app_spacing.dart';
import '../../shared/layout/public_scaffold.dart';
import '../../shared/widgets/mg_button.dart';

/// Privacy and terms pages. Phase 1 uses clearly-labelled placeholder copy that
/// is marked for legal review before public launch; it never pretends to be
/// approved legal text.
class LegalScreen extends StatelessWidget {
  const LegalScreen({super.key, required this.isPrivacy});

  final bool isPrivacy;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final body = isPrivacy ? l10n.privacyBody() : l10n.termsBody();
    final paragraphs = localizedParagraphs(body);

    return PublicScaffold(
      currentPath: isPrivacy ? AppRoutes.privacy : AppRoutes.terms,
      maxWidth: 860,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SizedBox(height: AppSpacing.lg),
          Text(
            isPrivacy ? l10n.privacyTitle : l10n.termsTitle,
            style: theme.textTheme.headlineMedium,
          ),
          const SizedBox(height: AppSpacing.md),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: theme.colorScheme.tertiaryContainer.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Icon(
                  Icons.gavel_outlined,
                  size: 20,
                  color: theme.colorScheme.onTertiaryContainer,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    l10n.legalPlaceholderNotice,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onTertiaryContainer,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          ...paragraphs.map(
            (paragraph) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.lg),
              child: Text(
                paragraph,
                style: theme.textTheme.bodyMedium?.copyWith(height: 1.65),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          MgButton(
            label: l10n.actionBack,
            variant: MgButtonVariant.secondary,
            icon: Icons.arrow_back,
            onPressed: () => context.pop(),
          ),
          const SizedBox(height: AppSpacing.xxl),
        ],
      ),
    );
  }
}
