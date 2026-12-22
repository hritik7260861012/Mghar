import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';

enum MgButtonVariant { primary, secondary, ghost, danger }

/// One button component for the whole product. Handles loading state so screens
/// cannot submit twice or show a fake success while work is in progress.
class MgButton extends StatelessWidget {
  const MgButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = MgButtonVariant.primary,
    this.icon,
    this.isLoading = false,
    this.expand = false,
    this.size = MgButtonSize.regular,
  });

  final String label;
  final VoidCallback? onPressed;
  final MgButtonVariant variant;
  final IconData? icon;
  final bool isLoading;
  final bool expand;
  final MgButtonSize size;

  @override
  Widget build(BuildContext context) {
    final height = size == MgButtonSize.compact ? 44.0 : 52.0;
    final effectiveOnPressed = isLoading ? null : onPressed;

    final iconWidget = isLoading
        ? SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2.2,
              color: _foregroundColor(context),
            ),
          )
        : (icon == null ? null : Icon(icon, size: 18));

    final child = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        if (iconWidget != null) ...<Widget>[
          iconWidget,
          const SizedBox(width: AppSpacing.sm),
        ],
        Flexible(
          child: Text(
            isLoading ? '…' : label,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );

    final button = switch (variant) {
      MgButtonVariant.primary => FilledButton(
        onPressed: effectiveOnPressed,
        style: FilledButton.styleFrom(
          minimumSize: Size(0, height),
          backgroundColor: AppColors.brandBlue,
          foregroundColor: Colors.white,
        ),
        child: child,
      ),
      MgButtonVariant.secondary => OutlinedButton(
        onPressed: effectiveOnPressed,
        style: OutlinedButton.styleFrom(minimumSize: Size(0, height)),
        child: child,
      ),
      MgButtonVariant.ghost => TextButton(
        onPressed: effectiveOnPressed,
        style: TextButton.styleFrom(minimumSize: Size(0, height)),
        child: child,
      ),
      MgButtonVariant.danger => FilledButton(
        onPressed: effectiveOnPressed,
        style: FilledButton.styleFrom(
          minimumSize: Size(0, height),
          backgroundColor: AppColors.danger,
          foregroundColor: Colors.white,
        ),
        child: child,
      ),
    };

    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }

  Color _foregroundColor(BuildContext context) {
    return switch (variant) {
      MgButtonVariant.primary || MgButtonVariant.danger => Colors.white,
      _ => Theme.of(context).colorScheme.primary,
    };
  }
}

enum MgButtonSize { compact, regular }
