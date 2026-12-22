import '../../data/models/property.dart';
import '../../data/models/verification_models.dart';
import 'app_localizations.dart';

extension PropertyStatusL10n on PropertyStatus {
  String label(AppLocalizations l10n) => switch (this) {
    PropertyStatus.draft => l10n.propertyStatusDraft,
    PropertyStatus.pendingApproval => l10n.propertyStatusPending,
    PropertyStatus.approved => l10n.propertyStatusApproved,
    PropertyStatus.rejected => l10n.propertyStatusRejected,
    PropertyStatus.archived => l10n.propertyStatusArchived,
    PropertyStatus.rented => l10n.propertyStatusRented,
  };
}

extension VerificationStatusL10n on VerificationStatus {
  String label(AppLocalizations l10n) => switch (this) {
    VerificationStatus.notSubmitted => l10n.ownerVerificationStatusNotSubmitted,
    VerificationStatus.pending => l10n.ownerVerificationStatusPending,
    VerificationStatus.approved => l10n.ownerVerificationStatusApproved,
    VerificationStatus.rejected => l10n.ownerVerificationStatusRejected,
  };
}

extension FurnishingStatusL10n on FurnishingStatus {
  String label(AppLocalizations l10n) => switch (this) {
    FurnishingStatus.unfurnished => l10n.propertyUnfurnished,
    FurnishingStatus.semiFurnished => l10n.propertySemiFurnished,
    FurnishingStatus.furnished => l10n.propertyFurnished,
  };
}
