import 'package:material_ui/material_ui.dart';

import '../../core/localization/app_localizations.dart';
import '../../core/theme/app_spacing.dart';
import 'mg_button.dart';

enum MgSnackType { info, success, error }

void showMgSnackBar(
  BuildContext context,
  String message, {
  MgSnackType type = MgSnackType.info,
}) {
  final theme = Theme.of(context);
  final icon = switch (type) {
    MgSnackType.success => Icons.check_circle_outline,
    MgSnackType.error => Icons.error_outline,
    MgSnackType.info => Icons.info_outline,
  };
  final color = switch (type) {
    MgSnackType.success => const Color(0xFF86EFAC),
    MgSnackType.error => const Color(0xFFFCA5A5),
    MgSnackType.info => theme.colorScheme.primary,
  };
  final messenger = ScaffoldMessenger.maybeOf(context);
  if (messenger == null) return;
  messenger
    ..clearSnackBars()
    ..showSnackBar(
      SnackBar(
        content: Row(
          children: <Widget>[
            Icon(icon, size: 18, color: color),
            const SizedBox(width: AppSpacing.sm),
            Expanded(child: Text(message)),
          ],
        ),
      ),
    );
}

void showErrorSnackBar(BuildContext context, String message) =>
    showMgSnackBar(context, message, type: MgSnackType.error);

void showSuccessSnackBar(BuildContext context, String message) =>
    showMgSnackBar(context, message, type: MgSnackType.success);

Future<bool> showMgConfirmationDialog(
  BuildContext context, {
  required String title,
  required String body,
  String? confirmLabel,
  String? cancelLabel,
  bool destructive = false,
}) async {
  final l10n = context.l10n;
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(title),
      content: Text(body),
      actionsPadding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        0,
        AppSpacing.lg,
        AppSpacing.lg,
      ),
      actions: <Widget>[
        MgButton(
          label: cancelLabel ?? l10n.actionCancel,
          onPressed: () => Navigator.of(dialogContext).pop(false),
          variant: MgButtonVariant.ghost,
          size: MgButtonSize.compact,
        ),
        MgButton(
          label: confirmLabel ?? l10n.actionConfirm,
          onPressed: () => Navigator.of(dialogContext).pop(true),
          variant: destructive
              ? MgButtonVariant.danger
              : MgButtonVariant.primary,
          size: MgButtonSize.compact,
        ),
      ],
    ),
  );
  return result ?? false;
}
