import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';

/// MGARH brand mark: a blue rounded tile with an "M" monogram and an orange
/// door accent, plus the wordmark. Vector-based so it stays crisp on all
/// densities and never depends on a downloaded asset.
class MgLogo extends StatelessWidget {
  const MgLogo({
    super.key,
    this.size = 40,
    this.showWordmark = true,
    this.onTap,
    this.forceLight = false,
  });

  final double size;
  final bool showWordmark;
  final VoidCallback? onTap;
  final bool forceLight;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final wordColor = forceLight ? Colors.white : theme.colorScheme.onSurface;

    final mark = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: AppColors.heroGradient,
        borderRadius: BorderRadius.circular(size * 0.28),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: AppColors.brandBlue.withValues(alpha: 0.25),
            blurRadius: size * 0.35,
            offset: Offset(0, size * 0.12),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: <Widget>[
          Positioned(
            right: size * 0.14,
            bottom: 0,
            width: size * 0.18,
            height: size * 0.42,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.brandOrange,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(size * 0.08),
                ),
              ),
            ),
          ),
          Center(
            child: Padding(
              padding: EdgeInsets.only(bottom: size * 0.04),
              child: Text(
                'M',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: size * 0.54,
                  fontWeight: FontWeight.w800,
                  height: 1,
                  letterSpacing: -1,
                ),
              ),
            ),
          ),
        ],
      ),
    );

    final content = Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        mark,
        if (showWordmark) ...<Widget>[
          SizedBox(width: size * 0.28),
          Text(
            'MGARH',
            style: TextStyle(
              color: wordColor,
              fontSize: size * 0.55,
              fontWeight: FontWeight.w800,
              letterSpacing: size * 0.09,
              height: 1,
            ),
          ),
        ],
      ],
    );

    if (onTap == null) return content;
    return Semantics(
      button: true,
      label: 'MGARH home',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xs),
          child: content,
        ),
      ),
    );
  }
}
