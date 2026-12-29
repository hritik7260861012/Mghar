import 'dart:async';

import 'package:flutter/foundation.dart' show SynchronousFuture;
import 'package:material_ui/material_ui.dart';

import '../errors/app_exception.dart';
import '../utils/validator_errors.dart';
import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';

enum AppLanguage {
  english('en', 'English', 'English'),
  hindi('hi', '\u0939\u093F\u0928\u094D\u0926\u0940', 'Hindi');

  const AppLanguage(this.code, this.nativeName, this.englishName);

  final String code;
  final String nativeName;
  final String englishName;

  Locale get locale => Locale(code);

  static AppLanguage fromCode(String? code) {
    return AppLanguage.values.firstWhere(
      (language) => language.code == code,
      orElse: () => AppLanguage.english,
    );
  }
}

/// Typed localization contract. Every user-facing string in MGARH is defined
/// here so missing translations become compile errors instead of runtime raw
/// keys. English and Hindi implementations must stay in sync.
abstract class AppLocalizations {
  const AppLocalizations();

  static AppLocalizations of(BuildContext context) {
    final value = Localizations.of<AppLocalizations>(context, AppLocalizations);
    assert(value != null, 'AppLocalizations not found in context');
    return value ?? const AppLocalizationsEn();
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('hi'),
  ];

  static AppLocalizations forLanguage(AppLanguage language) {
    return switch (language) {
      AppLanguage.english => const AppLocalizationsEn(),
      AppLanguage.hindi => const AppLocalizationsHi(),
    };
  }

  // Brand and navigation -----------------------------------------------------
  String get appName;
  String get appTagline;
  String get navHome;
  String get navLogin;
  String get navRegister;
  String get navLogout;
  String get navDashboard;
  String get navProfile;
  String get navSettings;
  String get navHelpSupport;
  String get navLanguage;
  String get navNotifications;
  String get navAdmin;
  String get navProperties;
  String get navBack;

  // Common actions -----------------------------------------------------------
  String get actionContinue;
  String get actionNext;
  String get actionBack;
  String get actionSkip;
  String get actionGetStarted;
  String get actionCancel;
  String get actionSave;
  String get actionRetry;
  String get actionClose;
  String get actionSearch;
  String get actionSubmit;
  String get actionSend;
  String get actionEdit;
  String get actionDelete;
  String get actionViewAll;
  String get actionViewDetails;
  String get actionContactOwner;
  String get actionRefresh;
  String get actionChange;
  String get actionUpload;
  String get actionRemove;
  String get actionConfirm;
  String get loading;
  String get optional;
  String get comingSoon;
  String get phase2ComingSoon;
  String get phase3ComingSoon;
  String get notAvailableYet;

  // Errors and states --------------------------------------------------------
  String get somethingWentWrong;
  String get tryAgain;
  String get noInternetTitle;
  String get noInternetBody;
  String get permissionDeniedTitle;
  String get permissionDeniedBody;
  String get sessionExpired;
  String get unexpectedError;
  String get serviceUnavailableTitle;
  String get serviceUnavailableBody;
  String get emptyStateTitle;
  String get unauthorizedTitle;
  String get unauthorizedBody;
  String get goToHome;
  String get notFoundTitle;
  String get notFoundBody;

  // Supabase configuration ---------------------------------------------------
  String get firebaseNotConfiguredTitle;
  String get firebaseNotConfiguredBody;
  String get firebaseNotConfiguredHint;
  String get firebaseAuthDisabledBanner;
  String get firebaseInitFailedTitle;

  // Validation ---------------------------------------------------------------
  String get fieldRequired;
  String get invalidEmail;
  String get invalidPhone;
  String get weakPassword;
  String get passwordMismatch;
  String get invalidName;
  String get invalidPinCode;
  String get invalidOtp;
  String get termsNotAccepted;
  String get invalidRole;

  /// Human readable label for a validation error.
  String validationMessage(FieldValidationError error);

  /// Human readable label for an application error.
  String errorMessage(AppErrorCode code);

  // Onboarding ---------------------------------------------------------------
  String get onboardingOneTitle;
  String get onboardingOneBody;
  String get onboardingTwoTitle;
  String get onboardingTwoBody;
  String get onboardingThreeTitle;
  String get onboardingThreeBody;
  String get onboardingFourTitle;
  String get onboardingFourBody;

  // Home ---------------------------------------------------------------------
  String get heroEyebrow;
  String get heroTitle;
  String get heroSubtitle;
  String get searchCityLabel;
  String get searchCityHint;
  String get propertyTypeLabel;
  String get anyPropertyType;
  String get maxMonthlyRentLabel;
  String get popularCitiesTitle;
  String get featuredPropertiesTitle;
  String get latestPropertiesTitle;
  String get browseByCategory;
  String get noPropertiesTitle;
  String get noPropertiesBody;
  String get noPropertiesSearchBody;
  String get categoryRoom;
  String get categoryPg;
  String get categoryFlat;
  String get categoryHostel;
  String get categoryRoomPlural;
  String get categoryPgPlural;
  String get categoryFlatPlural;
  String get categoryHostelPlural;

  // Authentication -----------------------------------------------------------
  String get loginTitle;
  String get loginSubtitle;
  String get loginWithEmailTab;
  String get loginWithPhoneTab;
  String get emailLabel;
  String get emailHint;
  String get passwordLabel;
  String get passwordHint;
  String get confirmPasswordLabel;
  String get fullNameLabel;
  String get fullNameHint;
  String get mobileLabel;
  String get mobileHint;
  String get preferredLanguageLabel;
  String get userRoleLabel;
  String get showPassword;
  String get hidePassword;
  String get forgotPassword;
  String get loginButton;
  String get loginWithOtpButton;
  String get noAccountPrompt;
  String get createAccount;
  String get haveAccountPrompt;
  String get loginWithAnotherAccount;
  String get logoutConfirmTitle;
  String get logoutConfirmBody;
  String get signedOutSuccess;
  String get accountSuspendedTitle;
  String get accountSuspendedBody;
  String get adminPublicRegistrationBlocked;

  // Registration -------------------------------------------------------------
  String get registerTitle;
  String get registerSubtitle;
  String get roleRenter;
  String get roleOwner;
  String get roleRenterDescription;
  String get roleOwnerDescription;
  String get passwordStrengthHint;
  String get termsPrefix;
  String get termsLink;
  String get andWord;
  String get privacyLink;
  String get registerButton;
  String get registrationSuccessTitle;
  String get registrationSuccessBody;
  String get emailVerificationSent;
  String get accountCreated;

  // Phone verification -------------------------------------------------------
  String get otpTitle;
  String otpSubtitle(String phone);
  String get otpCodeLabel;
  String get otpResendButton;
  String otpResendIn(int seconds);
  String get otpChangeNumber;
  String get otpVerifyButton;
  String get otpSentMessage;
  String get otpVerifiedMessage;
  String get otpAutoVerificationHint;
  String get phoneVerifiedBadge;
  String get linkPhoneTitle;
  String get linkPhoneSubtitle;

  // Forgot password ----------------------------------------------------------
  String get forgotPasswordTitle;
  String get forgotPasswordSubtitle;
  String get sendResetLink;
  String get resetEmailSentTitle;
  String get resetEmailSentBody;
  String get resetPasswordTitle;
  String get resetPasswordSubtitle;
  String get resetPasswordAction;
  String get resetPasswordSuccess;
  String get resetLinkInvalidTitle;
  String get resetLinkInvalidBody;
  String get requestNewResetLink;
  String get backToLogin;

  // Dashboard ----------------------------------------------------------------
  String welcomeUser(String name);
  String get renterDashboardTitle;
  String get renterDashboardSubtitle;
  String get ownerDashboardTitle;
  String get ownerDashboardSubtitle;
  String get adminDashboardTitle;
  String get adminDashboardSubtitle;
  String get dashboardSearchProperties;
  String get dashboardSearchPropertiesHint;
  String get dashboardFavorites;
  String get dashboardBookings;
  String get dashboardNotifications;
  String get dashboardSettings;
  String get dashboardHelp;
  String get dashboardMyProperties;
  String get dashboardAddProperty;
  String get dashboardBookingManagement;
  String get dashboardVerification;
  String get dashboardMyProfile;
  String get dashboardAccountSecurity;
  String get noNotificationsTitle;
  String get noNotificationsBody;
  String get noFavoritesTitle;
  String get noFavoritesBody;
  String get noBookingsTitle;
  String get noBookingsBody;
  String get noMyPropertiesTitle;
  String get noMyPropertiesBody;
  String get favoritesComingSoon;
  String get bookingsComingSoon;
  String get accountRoleFixedNotice;

  // Profile ------------------------------------------------------------------
  String get profileTitle;
  String get profileAccountInformation;
  String get profileMemberSince;
  String get profileEmailVerified;
  String get profilePhoneVerified;
  String get profileVerified;
  String get profileNotVerified;
  String get profileChangePhoto;
  String get profileRemovePhoto;
  String get profilePhotoUpdated;
  String get profileUpdatedSuccess;
  String get profileEditTitle;
  String get profileEmailManaged;
  String get profileRoleManaged;
  String get profileMobileManaged;
  String get profileAccountStatus;
  String get accountStatusActive;
  String get accountStatusPending;
  String get accountStatusSuspended;
  String get accountStatusDeactivated;
  String get accountInfoNote;

  // Settings -----------------------------------------------------------------
  String get settingsTitle;
  String get settingsAppearance;
  String get settingsThemeLight;
  String get settingsThemeDark;
  String get settingsThemeSystem;
  String get settingsLanguage;
  String get settingsNotifications;
  String get settingsNotificationsDescription;
  String get settingsAccount;
  String get settingsLegal;
  String get settingsLanguageUpdated;
  String get settingsSaved;
  String get settingsNotificationPermissionDenied;
  String get settingsNotificationPermissionGranted;
  String get settingsVersion;

  // Property card / search ---------------------------------------------------
  String get propertyPerMonth;
  String get propertyDeposit;
  String get propertyFurnished;
  String get propertyUnfurnished;
  String get propertySemiFurnished;
  String get propertyAvailableFrom;
  String get propertyOwnerVerified;
  String get propertyCategory;
  String get shareProperty;
  String get directions;
  String get searchResultsTitle;
  String searchResultsCount(int count);
  String get noSearchResultsTitle;
  String get cityLabel;
  String get stateLabel;
  String get localityLabel;
  String get pinCodeLabel;
  String get addressLabel;
  String get landmarkLabel;
  String get monthlyRentLabel;
  String get depositLabel;

  // Help & support -----------------------------------------------------------
  String get helpTitle;
  String get helpSubtitle;
  String get helpFaqTitle;
  String get helpFaqOneQuestion;
  String get helpFaqOneAnswer;
  String get helpFaqTwoQuestion;
  String get helpFaqTwoAnswer;
  String get helpFaqThreeQuestion;
  String get helpFaqThreeAnswer;
  String get helpContactTitle;
  String get helpContactBody;
  String get helpEmailSupport;
  String get helpFormTitle;
  String get supportSubjectLabel;
  String get supportSubjectHint;
  String get supportMessageLabel;
  String get supportMessageHint;
  String get supportSendButton;
  String get supportSuccessTitle;
  String get supportSuccessBody;
  String get supportLoginRequired;

  // Legal --------------------------------------------------------------------
  String get privacyTitle;
  String get termsTitle;
  String get legalPlaceholderNotice;
  String privacyBody();
  String termsBody();

  // Admin --------------------------------------------------------------------
  String get adminOverview;
  String get adminSidebarDashboard;
  String get adminSidebarUsers;
  String get adminSidebarProperties;
  String get adminSidebarVerifications;
  String get adminSidebarReports;
  String get adminSidebarNotifications;
  String get adminSidebarAuditLogs;
  String get adminSidebarSettings;
  String get adminMetricUsers;
  String get adminMetricPendingProperties;
  String get adminMetricPendingVerifications;
  String get adminMetricOpenReports;
  String get adminMetricsUnavailable;
  String get adminUsersTitle;
  String get adminUsersEmpty;
  String get adminPropertiesTitle;
  String get adminPropertiesEmpty;
  String get adminVerificationsTitle;
  String get adminVerificationsEmpty;
  String get adminReportsTitle;
  String get adminReportsEmpty;
  String get adminAuditLogsTitle;
  String get adminAuditLogsEmpty;
  String get adminNotificationsTitle;
  String get adminNotificationsBody;
  String get adminSettingsTitle;
  String get adminSettingsBody;
  String get adminProtectedNotice;
  String get adminAccessDeniedTitle;
  String get adminAccessDeniedBody;
  String get adminClaimMissingBody;
  String get adminReadOnlyNotice;

  // Footer -------------------------------------------------------------------
  String get footerTagline;
  String get footerQuickLinks;
  String get footerForRenters;
  String get footerForOwners;
  String get footerLegal;
  String get footerContact;
  String get footerFindRooms;
  String get footerPostProperty;
  String get footerRenterDashboard;
  String get footerOwnerDashboard;
  String get footerCopyright;
  String get footerMadeForIndia;
  String get languageEnglish;
  String get languageHindi;

  // Notifications ------------------------------------------------------------
  String get notificationsTitle;
  String get notificationTapHint;
  String get notificationMarkRead;
  String get notificationsAllRead;

  // Support / misc -----------------------------------------------------------
  String get signInRequired;
  String get signInRequiredBody;
  String get goToLogin;
  String get ownerOnlyRoute;
  String get renterOnlyRoute;
  String get locationExternalNotice;
  String get secureOwnershipNotice;
  String get profileIncompleteTitle;
  String get profileIncompleteBody;

  // Phase 2: owner listing form ---------------------------------------------
  String get propertyFormAddTitle;
  String get propertyFormEditTitle;
  String get propertyFormSubtitle;
  String get propertyTitleLabel;
  String get propertyTitleHint;
  String get propertyDescriptionLabel;
  String get propertyDescriptionHint;
  String get propertyImagesLabel;
  String get propertyImagesHint;
  String get propertyImagesAdd;
  String get propertyImagesEmpty;
  String get propertyImagesLimit;
  String get propertyAvailableFromLabel;
  String get propertyAvailableFromNone;
  String get propertySaveDraft;
  String get propertySubmitForReview;
  String get propertySavedDraft;
  String get propertySubmittedForReview;
  String get propertyDeleted;
  String get propertyDeleteConfirmTitle;
  String get propertyDeleteConfirmBody;
  String get propertySubmitConfirmTitle;
  String get propertySubmitConfirmBody;
  String get propertyUnderReviewNotice;
  String get propertyImageRequired;
  String get propertyAddressLineLabel;
  String get propertyLandmarkLabel;
  String get propertyLocalityHint;
  String get propertyCityHint;
  String get propertyStateHint;
  String get propertyRentHint;
  String get propertyDepositHint;
  String get propertyLatitudeLabel;
  String get propertyLongitudeLabel;
  String get propertyTitleInvalid;
  String get propertyDescriptionInvalid;
  String get propertyRentInvalid;
  String get propertyDepositInvalid;
  String get propertyCoordinatesInvalid;
  String get propertyImagesInvalid;
  String get propertyTextInvalid;
  String get propertyStatusDraft;
  String get propertyStatusPending;
  String get propertyStatusApproved;
  String get propertyStatusRejected;
  String get propertyStatusArchived;
  String get propertyStatusRented;
  String get propertyEditAction;
  String get propertySubmitAction;
  String get propertyRejectionReasonLabel;

  // Phase 2: owner verification --------------------------------------------
  String get ownerVerificationSubtitle;
  String get ownerVerificationStatusLabel;
  String get ownerVerificationStatusNotSubmitted;
  String get ownerVerificationStatusPending;
  String get ownerVerificationStatusApproved;
  String get ownerVerificationStatusRejected;
  String get ownerVerificationDocsLabel;
  String get ownerVerificationDocsHint;
  String get ownerVerificationSubmit;
  String get ownerVerificationSubmitted;
  String get ownerVerificationNotesLabel;
  String get ownerVerificationResubmitHint;
  String get ownerVerificationPendingNotice;
  String get ownerVerificationApprovedNotice;
  String get ownerVerificationRejectedNotice;
  String get ownerVerificationDocumentLabel;
  String get ownerVerificationNoDocuments;
  String get ownerVerificationUploadDocuments;

  // Phase 2: admin moderation -----------------------------------------------
  String get adminModerationNotice;
  String get adminApprove;
  String get adminReject;
  String get adminRejectTitle;
  String get adminRejectReasonLabel;
  String get adminRejectReasonHint;
  String get adminRejectReasonRequired;
  String get adminPropertyApproved;
  String get adminPropertyRejected;
  String get adminVerificationApproved;
  String get adminVerificationRejected;
  String get adminVerificationDocumentsTitle;
  String get adminVerificationNoDocuments;
  String get adminViewDocument;
  String get adminDocumentOpenFailed;
  String get adminVerificationSubmittedAt;
  String get adminBroadcastSubtitle;
  String get adminBroadcastTitleLabel;
  String get adminBroadcastTitleHint;
  String get adminBroadcastBodyLabel;
  String get adminBroadcastBodyHint;
  String get adminBroadcastSend;
  String get adminBroadcastConfirmTitle;
  String get adminBroadcastConfirmBody;
  String adminBroadcastSent(int recipients, int delivered);
  String get adminActionFailedNotice;

  // Phase 2: account deletion ------------------------------------------------
  String get settingsDeleteAccount;
  String get settingsDeleteAccountDescription;
  String get settingsDeleteAccountConfirmTitle;
  String get settingsDeleteAccountConfirmBody;
  String get settingsDeleteAccountConfirmLabel;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => AppLocalizations.supportedLocales.any(
    (l) => l.languageCode == locale.languageCode,
  );

  @override
  Future<AppLocalizations> load(Locale locale) {
    final language = AppLanguage.fromCode(locale.languageCode);
    return SynchronousFuture<AppLocalizations>(
      AppLocalizations.forLanguage(language),
    );
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

extension AppLocalizationsContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

/// Splits localized paragraphs into a list for document-style legal pages.
List<String> localizedParagraphs(String body) => body
    .split('\n\n')
    .map((paragraph) => paragraph.trim())
    .where((paragraph) => paragraph.isNotEmpty)
    .toList(growable: false);

/// Keeps `material_ui` import meaningful for widgets that resolve text styles
/// through localization helpers.
TextStyle? localizedBodyStyle(BuildContext context) =>
    Theme.of(context).textTheme.bodyMedium;
