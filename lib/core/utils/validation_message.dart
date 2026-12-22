import 'package:material_ui/material_ui.dart';

import '../localization/app_localizations.dart';
import 'validator_errors.dart';

/// Converts a pure validator error into the localized message shown by forms.
String? validationMessage(BuildContext context, FieldValidationError? error) {
  if (error == null) return null;
  return context.l10n.validationMessage(error);
}
