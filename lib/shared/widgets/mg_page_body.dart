import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_spacing.dart';

/// Standard responsive page width and padding used by every marketing,
/// dashboard and admin screen.
class MgPageBody extends StatelessWidget {
  const MgPageBody({
    super.key,
    required this.child,
    this.maxWidth = AppSpacing.maxContentWidth,
    this.padding,
    this.scrollable = true,
    this.centerHorizontally = true,
  });

  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry? padding;
  final bool scrollable;
  final bool centerHorizontally;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final effectivePadding = padding ?? Breakpoints.horizontalPadding(width);
    final content = Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(padding: effectivePadding, child: child),
      ),
    );
    if (!scrollable) return content;
    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
      child: content,
    );
  }
}

class MgDivider extends StatelessWidget {
  const MgDivider({super.key, this.height = AppSpacing.xl});

  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: Center(
        child: Divider(color: Theme.of(context).colorScheme.outlineVariant),
      ),
    );
  }
}

/// Placeholder panel for features scheduled for a later phase. It is explicit
/// about not being implemented instead of pretending to work.
class MgComingSoonPanel extends StatelessWidget {
  const MgComingSoonPanel({
    super.key,
    required this.title,
    required this.body,
    this.icon = Icons.schedule_outlined,
  });

  final String title;
  final String body;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(
          color: theme.colorScheme.primary.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, color: theme.colorScheme.primary),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(title, style: theme.textTheme.titleSmall),
                const SizedBox(height: 4),
                Text(
                  body,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
