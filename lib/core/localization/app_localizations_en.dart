import '../errors/app_exception.dart';
import '../utils/validator_errors.dart';
import 'app_localizations.dart';

class AppLocalizationsEn extends AppLocalizations {
  const AppLocalizationsEn();

  @override
  String get appName => 'MGARH';
  @override
  String get appTagline => 'Find a room. Build a home.';
  @override
  String get navHome => 'Home';
  @override
  String get navLogin => 'Login';
  @override
  String get navRegister => 'Register';
  @override
  String get navLogout => 'Logout';
  @override
  String get navDashboard => 'Dashboard';
  @override
  String get navProfile => 'Profile';
  @override
  String get navSettings => 'Settings';
  @override
  String get navHelpSupport => 'Help & Support';
  @override
  String get navLanguage => 'Language';
  @override
  String get navNotifications => 'Notifications';
  @override
  String get navAdmin => 'Admin';
  @override
  String get navProperties => 'Properties';
  @override
  String get navBack => 'Back';

  @override
  String get actionContinue => 'Continue';
  @override
  String get actionNext => 'Next';
  @override
  String get actionBack => 'Back';
  @override
  String get actionSkip => 'Skip';
  @override
  String get actionGetStarted => 'Get started';
  @override
  String get actionCancel => 'Cancel';
  @override
  String get actionSave => 'Save';
  @override
  String get actionRetry => 'Retry';
  @override
  String get actionClose => 'Close';
  @override
  String get actionSearch => 'Search';
  @override
  String get actionSubmit => 'Submit';
  @override
  String get actionSend => 'Send';
  @override
  String get actionEdit => 'Edit';
  @override
  String get actionDelete => 'Delete';
  @override
  String get actionViewAll => 'View all';
  @override
  String get actionViewDetails => 'View details';
  @override
  String get actionContactOwner => 'Contact owner';
  @override
  String get actionRefresh => 'Refresh';
  @override
  String get actionChange => 'Change';
  @override
  String get actionUpload => 'Upload';
  @override
  String get actionRemove => 'Remove';
  @override
  String get actionConfirm => 'Confirm';
  @override
  String get loading => 'Loading…';
  @override
  String get optional => 'Optional';
  @override
  String get comingSoon => 'Coming soon';
  @override
  String get phase2ComingSoon => 'This feature arrives in Phase 2.';
  @override
  String get phase3ComingSoon => 'This feature arrives in Phase 3.';
  @override
  String get notAvailableYet => 'Not available yet';

  @override
  String get somethingWentWrong => 'Something went wrong';
  @override
  String get tryAgain => 'Please try again.';
  @override
  String get noInternetTitle => 'No internet connection';
  @override
  String get noInternetBody =>
      'Check your connection and try again. Your information is safe.';
  @override
  String get permissionDeniedTitle => 'Access denied';
  @override
  String get permissionDeniedBody =>
      'You do not have permission to perform this action.';
  @override
  String get sessionExpired =>
      'Your session has expired. Please sign in again.';
  @override
  String get unexpectedError => 'An unexpected error occurred.';
  @override
  String get serviceUnavailableTitle => 'Service unavailable';
  @override
  String get serviceUnavailableBody =>
      'The service is temporarily unavailable. Please try again shortly.';
  @override
  String get emptyStateTitle => 'Nothing here yet';
  @override
  String get unauthorizedTitle => 'You do not have access';
  @override
  String get unauthorizedBody =>
      'This area is restricted. Sign in with an account that has permission, or return home.';
  @override
  String get goToHome => 'Go to home';
  @override
  String get notFoundTitle => 'Page not found';
  @override
  String get notFoundBody =>
      'The page you are looking for does not exist or has moved.';

  @override
  String get firebaseNotConfiguredTitle => 'Supabase setup required';
  @override
  String get firebaseNotConfiguredBody =>
      'MGARH is not connected to a Supabase project yet. Authentication, profiles and property data stay disabled until real project credentials are added.';
  @override
  String get firebaseNotConfiguredHint =>
      'Add MGARH_SUPABASE_URL and MGARH_SUPABASE_ANON_KEY with --dart-define, run supabase/migrations/0001_init.sql, and see docs/SUPABASE_SETUP.md.';
  @override
  String get firebaseAuthDisabledBanner =>
      'Supabase is not configured. Sign-in and data features are disabled.';
  @override
  String get firebaseInitFailedTitle => 'Supabase could not start';

  @override
  String get fieldRequired => 'This field is required';
  @override
  String get invalidEmail => 'Enter a valid email address';
  @override
  String get invalidPhone => 'Enter a valid 10-digit Indian mobile number';
  @override
  String get weakPassword =>
      'Use at least 8 characters with letters and numbers';
  @override
  String get passwordMismatch => 'Passwords do not match';
  @override
  String get invalidName => 'Enter your full name (2–80 characters)';
  @override
  String get invalidPinCode => 'Enter a valid 6-digit PIN code';
  @override
  String get invalidOtp => 'Enter the 6-digit code';
  @override
  String get termsNotAccepted =>
      'Please accept the Terms and Privacy Policy to continue';
  @override
  String get invalidRole => 'Select a valid account type';

  @override
  String validationMessage(FieldValidationError error) => switch (error) {
    FieldValidationError.required => fieldRequired,
    FieldValidationError.invalidEmail => invalidEmail,
    FieldValidationError.invalidPhone => invalidPhone,
    FieldValidationError.weakPassword => weakPassword,
    FieldValidationError.passwordMismatch => passwordMismatch,
    FieldValidationError.invalidName => invalidName,
    FieldValidationError.invalidPinCode => invalidPinCode,
    FieldValidationError.invalidOtp => invalidOtp,
    FieldValidationError.termsNotAccepted => termsNotAccepted,
    FieldValidationError.invalidRole => invalidRole,
    FieldValidationError.invalidValue => somethingWentWrong,
  };

  @override
  String errorMessage(AppErrorCode code) => switch (code) {
    AppErrorCode.authNotConfigured => firebaseNotConfiguredBody,
    AppErrorCode.authInvalidCredentials ||
    AppErrorCode.authWrongPassword => 'Incorrect email or password.',
    AppErrorCode.authEmailInUse => 'An account already uses this email.',
    AppErrorCode.authUserNotFound => 'No account found for these details.',
    AppErrorCode.authWeakPassword => weakPassword,
    AppErrorCode.authTooManyRequests =>
      'Too many attempts. Please wait a few minutes and try again.',
    AppErrorCode.authInvalidVerificationCode =>
      'The verification code is invalid or has expired.',
    AppErrorCode.authPhoneInUse =>
      'This mobile number is already linked to another account.',
    AppErrorCode.authAdminRegistrationBlocked =>
      'Admin accounts cannot be created through public registration.',
    AppErrorCode.authAccountSuspended =>
      'This account is suspended. Contact support for help.',
    AppErrorCode.authAccountDisabled =>
      'This account has been disabled. Contact support for help.',
    AppErrorCode.authProfileMissing => 'Your account profile could not be found. Contact support before signing in again.',
    AppErrorCode.authOperationNotAllowed =>
      'This sign-in method is not enabled for MGARH. Contact support.',
    AppErrorCode.authRequiresRecentLogin =>
      'Please sign in again to complete this security-sensitive change.',
    AppErrorCode.authPhoneVerificationFailed =>
      'Mobile verification failed. Check the number and try again.',
    AppErrorCode.authSessionExpired => sessionExpired,
    AppErrorCode.authEmailNotVerified =>
      'Verify your email address before continuing.',
    AppErrorCode.authRecaptchaFailed =>
      'Could not verify that you are human. Refresh and try again.',
    AppErrorCode.authEmailSendFailed => 'We could not send the email right now. Please try again in a few minutes.',
    AppErrorCode.authPasswordResetFailed =>
      'Could not update your password. Request a new reset link and try again.',
    AppErrorCode.registrationIncomplete => 'Your account was created but your profile could not be saved. Please contact support so setup can be completed safely.',
    AppErrorCode.networkUnavailable ||
    AppErrorCode.serviceUnavailable => noInternetBody,
    AppErrorCode.rateLimited =>
      'Too many requests. Please wait a moment and try again.',
    AppErrorCode.preconditionFailed =>
      'This action is not available right now. Refresh and try again.',
    AppErrorCode.permissionDenied => permissionDeniedBody,
    AppErrorCode.documentNotFound => 'The requested record was not found.',
    AppErrorCode.invalidInput ||
    AppErrorCode.requiredField ||
    AppErrorCode.invalidData => 'Some information is missing or invalid.',
    AppErrorCode.invalidEmail ||
    AppErrorCode.invalidPhone ||
    AppErrorCode.weakPassword ||
    AppErrorCode.passwordMismatch ||
    AppErrorCode.invalidName ||
    AppErrorCode.invalidPinCode ||
    AppErrorCode.invalidOtp ||
    AppErrorCode.termsNotAccepted ||
    AppErrorCode.invalidRole => validationMessage(
      FieldValidationError.invalidValue,
    ),
    AppErrorCode.storageInvalidType =>
      'Only JPEG, PNG or WebP images are allowed.',
    AppErrorCode.storageTooLarge =>
      'That file is too large. Choose a smaller file.',
    AppErrorCode.storageUploadFailed => 'Upload failed. Please try again.',
    AppErrorCode.storageDeleteFailed => 'Could not delete the file.',
    AppErrorCode.adminClaimRequired => adminClaimMissingBody,
    AppErrorCode.adminActionFailed =>
      'The administrative action could not be completed.',
    AppErrorCode.conflict =>
      'This record was changed by someone else. Refresh and try again.',
    AppErrorCode.unknown => somethingWentWrong,
  };

  @override
  String get onboardingOneTitle => 'Find your perfect room';
  @override
  String get onboardingOneBody =>
      'Explore rooms, PGs, flats and hostels across India with clear monthly rent and location details.';
  @override
  String get onboardingTwoTitle => 'Connect directly with owners';
  @override
  String get onboardingTwoBody =>
      'No middlemen and no hidden charges. MGARH helps you reach property owners directly.';
  @override
  String get onboardingThreeTitle => 'Every rental, one platform';
  @override
  String get onboardingThreeBody =>
      'Filter by city, property type and budget to shortlist places that actually fit your life.';
  @override
  String get onboardingFourTitle => 'Manage your rental journey';
  @override
  String get onboardingFourBody =>
      'Save favourites, send booking requests and keep every update in one organised place.';

  @override
  String get heroEyebrow => 'Rentals across India';
  @override
  String get heroTitle => 'Find a room that feels like home.';
  @override
  String get heroSubtitle =>
      'Search verified listings for rooms, PGs, flats and hostels — and talk to owners directly.';
  @override
  String get searchCityLabel => 'City';
  @override
  String get searchCityHint => 'Search by city or locality';
  @override
  String get propertyTypeLabel => 'Property type';
  @override
  String get anyPropertyType => 'Any type';
  @override
  String get maxMonthlyRentLabel => 'Monthly budget';
  @override
  String get popularCitiesTitle => 'Popular cities';
  @override
  String get featuredPropertiesTitle => 'Featured properties';
  @override
  String get latestPropertiesTitle => 'Latest properties';
  @override
  String get browseByCategory => 'Browse by category';
  @override
  String get noPropertiesTitle => 'No properties yet';
  @override
  String get noPropertiesBody =>
      'Approved listings will appear here as owners publish them. MGARH never shows sample or fabricated properties.';
  @override
  String get noPropertiesSearchBody =>
      'No approved listings match these filters yet. Try a different city or budget.';
  @override
  String get categoryRoom => 'Room';
  @override
  String get categoryPg => 'PG';
  @override
  String get categoryFlat => 'Flat';
  @override
  String get categoryHostel => 'Hostel';
  @override
  String get categoryRoomPlural => 'Rooms';
  @override
  String get categoryPgPlural => 'PGs';
  @override
  String get categoryFlatPlural => 'Flats';
  @override
  String get categoryHostelPlural => 'Hostels';

  @override
  String get loginTitle => 'Welcome back';
  @override
  String get loginSubtitle => 'Sign in to continue your rental journey.';
  @override
  String get loginWithEmailTab => 'Email';
  @override
  String get loginWithPhoneTab => 'Mobile OTP';
  @override
  String get emailLabel => 'Email address';
  @override
  String get emailHint => 'you@example.com';
  @override
  String get passwordLabel => 'Password';
  @override
  String get passwordHint => 'Enter your password';
  @override
  String get confirmPasswordLabel => 'Confirm password';
  @override
  String get fullNameLabel => 'Full name';
  @override
  String get fullNameHint => 'As per your ID';
  @override
  String get mobileLabel => 'Mobile number';
  @override
  String get mobileHint => '10-digit mobile number';
  @override
  String get preferredLanguageLabel => 'Preferred language';
  @override
  String get userRoleLabel => 'I am a';
  @override
  String get showPassword => 'Show password';
  @override
  String get hidePassword => 'Hide password';
  @override
  String get forgotPassword => 'Forgot password?';
  @override
  String get loginButton => 'Sign in';
  @override
  String get loginWithOtpButton => 'Send OTP';
  @override
  String get noAccountPrompt => 'New to MGARH?';
  @override
  String get createAccount => 'Create an account';
  @override
  String get haveAccountPrompt => 'Already have an account?';
  @override
  String get loginWithAnotherAccount => 'Sign in with another account';
  @override
  String get logoutConfirmTitle => 'Sign out of MGARH?';
  @override
  String get logoutConfirmBody =>
      'You will need to verify your identity again to access your dashboard.';
  @override
  String get signedOutSuccess => 'You have been signed out.';
  @override
  String get accountSuspendedTitle => 'Account suspended';
  @override
  String get accountSuspendedBody =>
      'This MGARH account is suspended. Contact support to resolve the issue.';
  @override
  String get adminPublicRegistrationBlocked =>
      'Admin accounts are created by MGARH only. Public registration is limited to renter and owner accounts.';

  @override
  String get registerTitle => 'Create your MGARH account';
  @override
  String get registerSubtitle =>
      'Join as a renter looking for a home, or as an owner listing a property.';
  @override
  String get roleRenter => 'Renter';
  @override
  String get roleOwner => 'Owner';
  @override
  String get roleRenterDescription => 'I am looking for a place to rent';
  @override
  String get roleOwnerDescription => 'I want to list my property';
  @override
  String get passwordStrengthHint =>
      'Minimum 8 characters, including letters and numbers.';
  @override
  String get termsPrefix => 'I agree to the ';
  @override
  String get termsLink => 'Terms & Conditions';
  @override
  String get andWord => 'and';
  @override
  String get privacyLink => 'Privacy Policy';
  @override
  String get registerButton => 'Create account';
  @override
  String get registrationSuccessTitle => 'Account created';
  @override
  String get registrationSuccessBody =>
      'Your MGARH account is ready. You can now search properties or list your own.';
  @override
  String get emailVerificationSent =>
      'We sent a verification link to your email address.';
  @override
  String get accountCreated => 'Your account has been created.';

  @override
  String get otpTitle => 'Verify your mobile number';
  @override
  String otpSubtitle(String phone) => 'We sent a 6-digit code to $phone.';
  @override
  String get otpCodeLabel => 'Verification code';
  @override
  String get otpResendButton => 'Resend code';
  @override
  String otpResendIn(int seconds) => 'Resend in ${seconds}s';
  @override
  String get otpChangeNumber => 'Change number';
  @override
  String get otpVerifyButton => 'Verify & continue';
  @override
  String get otpSentMessage => 'Verification code sent.';
  @override
  String get otpVerifiedMessage => 'Mobile number verified.';
  @override
  String get otpAutoVerificationHint =>
      'On Android, MGARH may detect the code automatically.';
  @override
  String get phoneVerifiedBadge => 'Phone verified';
  @override
  String get linkPhoneTitle => 'Add your mobile number';
  @override
  String get linkPhoneSubtitle =>
      'Add a verified mobile number so owners and renters can trust your account.';

  @override
  String get forgotPasswordTitle => 'Reset your password';
  @override
  String get forgotPasswordSubtitle =>
      'Enter the email address registered with MGARH and we will send a secure reset link.';
  @override
  String get sendResetLink => 'Send reset link';
  @override
  String get resetEmailSentTitle => 'Check your inbox';
  @override
  String get resetEmailSentBody =>
      'If an MGARH account exists for that email, a password reset link is on its way. Check your spam folder if it does not arrive.';
  @override
  String get resetPasswordTitle => 'Set a new password';
  @override
  String get resetPasswordSubtitle =>
      'Choose a strong password for your MGARH account.';
  @override
  String get resetPasswordAction => 'Update password';
  @override
  String get resetPasswordSuccess =>
      'Your password was updated. Sign in with your new password.';
  @override
  String get resetLinkInvalidTitle => 'Reset link is invalid or expired';
  @override
  String get resetLinkInvalidBody =>
      'Open the latest password reset link from your email, or request a new one.';
  @override
  String get requestNewResetLink => 'Request a new link';
  @override
  String get backToLogin => 'Back to login';

  @override
  String welcomeUser(String name) => 'Welcome, $name';
  @override
  String get renterDashboardTitle => 'Renter dashboard';
  @override
  String get renterDashboardSubtitle =>
      'Search, shortlist and manage your rental journey.';
  @override
  String get ownerDashboardTitle => 'Owner dashboard';
  @override
  String get ownerDashboardSubtitle =>
      'Manage your listings and connect with renters.';
  @override
  String get adminDashboardTitle => 'Admin dashboard';
  @override
  String get adminDashboardSubtitle =>
      'Moderate listings, verify owners and keep MGARH trustworthy.';
  @override
  String get dashboardSearchProperties => 'Search properties';
  @override
  String get dashboardSearchPropertiesHint =>
      'Explore approved rooms, PGs, flats and hostels.';
  @override
  String get dashboardFavorites => 'Favourites';
  @override
  String get dashboardBookings => 'Booking requests';
  @override
  String get dashboardNotifications => 'Notifications';
  @override
  String get dashboardSettings => 'Settings';
  @override
  String get dashboardHelp => 'Help & support';
  @override
  String get dashboardMyProperties => 'My properties';
  @override
  String get dashboardAddProperty => 'Add property';
  @override
  String get dashboardBookingManagement => 'Booking management';
  @override
  String get dashboardVerification => 'Owner verification';
  @override
  String get dashboardMyProfile => 'My profile';
  @override
  String get dashboardAccountSecurity => 'Account & security';
  @override
  String get noNotificationsTitle => 'No notifications yet';
  @override
  String get noNotificationsBody =>
      'Account and booking updates will appear here.';
  @override
  String get noFavoritesTitle => 'No favourites saved';
  @override
  String get noFavoritesBody =>
      'Save a property from its details page and it will show up here.';
  @override
  String get noBookingsTitle => 'No booking requests';
  @override
  String get noBookingsBody =>
      'Booking requests you send or receive will be listed here.';
  @override
  String get noMyPropertiesTitle => 'No properties listed';
  @override
  String get noMyPropertiesBody =>
      'Add your first property in Phase 2, or check back once listings are live.';
  @override
  String get favoritesComingSoon =>
      'Favourites are being connected to live listings in Phase 2.';
  @override
  String get bookingsComingSoon =>
      'Booking requests are scheduled for Phase 3 and are not active yet.';
  @override
  String get accountRoleFixedNotice =>
      'Your account type is fixed for security. Contact support if it needs correction.';

  @override
  String get profileTitle => 'My profile';
  @override
  String get profileAccountInformation => 'Account information';
  @override
  String get profileMemberSince => 'Member since';
  @override
  String get profileEmailVerified => 'Email verified';
  @override
  String get profilePhoneVerified => 'Mobile verified';
  @override
  String get profileVerified => 'Verified';
  @override
  String get profileNotVerified => 'Not verified';
  @override
  String get profileChangePhoto => 'Change photo';
  @override
  String get profileRemovePhoto => 'Remove photo';
  @override
  String get profilePhotoUpdated => 'Profile photo updated.';
  @override
  String get profileUpdatedSuccess => 'Profile updated.';
  @override
  String get profileEditTitle => 'Edit profile';
  @override
  String get profileEmailManaged =>
      'Email changes are managed by MGARH support to protect account recovery.';
  @override
  String get profileRoleManaged =>
      'Account type cannot be changed from the app. This is enforced by security rules.';
  @override
  String get profileMobileManaged =>
      'Verify a mobile number to display it on your profile.';
  @override
  String get profileAccountStatus => 'Account status';
  @override
  String get accountStatusActive => 'Active';
  @override
  String get accountStatusPending => 'Pending verification';
  @override
  String get accountStatusSuspended => 'Suspended';
  @override
  String get accountStatusDeactivated => 'Deactivated';
  @override
  String get accountInfoNote =>
      'Private account details are visible only to you and authorised MGARH administrators.';

  @override
  String get settingsTitle => 'Settings';
  @override
  String get settingsAppearance => 'Appearance';
  @override
  String get settingsThemeLight => 'Light';
  @override
  String get settingsThemeDark => 'Dark';
  @override
  String get settingsThemeSystem => 'System';
  @override
  String get settingsLanguage => 'Language';
  @override
  String get settingsNotifications => 'Notifications';
  @override
  String get settingsNotificationsDescription =>
      'Receive account and booking updates on this device.';
  @override
  String get settingsAccount => 'Account';
  @override
  String get settingsLegal => 'Legal';
  @override
  String get settingsLanguageUpdated => 'Language updated.';
  @override
  String get settingsSaved => 'Settings saved.';
  @override
  String get settingsNotificationPermissionDenied =>
      'Notification permission was not granted. You can enable it in system settings.';
  @override
  String get settingsNotificationPermissionGranted =>
      'Notifications enabled for this device.';
  @override
  String get settingsVersion => 'App version';

  @override
  String get propertyPerMonth => '/ month';
  @override
  String get propertyDeposit => 'Deposit';
  @override
  String get propertyFurnished => 'Furnished';
  @override
  String get propertyUnfurnished => 'Unfurnished';
  @override
  String get propertySemiFurnished => 'Semi-furnished';
  @override
  String get propertyAvailableFrom => 'Available from';
  @override
  String get propertyOwnerVerified => 'Verified owner';
  @override
  String get propertyCategory => 'Category';
  @override
  String get shareProperty => 'Share';
  @override
  String get directions => 'Get directions';
  @override
  String get searchResultsTitle => 'Search results';
  @override
  String searchResultsCount(int count) =>
      '$count ${count == 1 ? 'property' : 'properties'} found';
  @override
  String get noSearchResultsTitle => 'No matching properties';
  @override
  String get cityLabel => 'City';
  @override
  String get stateLabel => 'State';
  @override
  String get localityLabel => 'Locality';
  @override
  String get pinCodeLabel => 'PIN code';
  @override
  String get addressLabel => 'Address';
  @override
  String get landmarkLabel => 'Landmark';
  @override
  String get monthlyRentLabel => 'Monthly rent';
  @override
  String get depositLabel => 'Security deposit';

  @override
  String get helpTitle => 'Help & support';
  @override
  String get helpSubtitle =>
      'Answers to common questions, and a direct line to the MGARH team.';
  @override
  String get helpFaqTitle => 'Frequently asked questions';
  @override
  String get helpFaqOneQuestion => 'How do I contact a property owner?';
  @override
  String get helpFaqOneAnswer =>
      'Property contact details are shared once listings go live in Phase 2. MGARH never charges rent, deposits or booking fees.';
  @override
  String get helpFaqTwoQuestion => 'Why can I not see any properties?';
  @override
  String get helpFaqTwoAnswer =>
      'MGARH only displays approved, real listings. When owners publish and moderators approve properties, they appear in search.';
  @override
  String get helpFaqThreeQuestion => 'Can I change my account type?';
  @override
  String get helpFaqThreeAnswer =>
      'Account types are protected for security. Contact support if your account was created with the wrong type.';
  @override
  String get helpContactTitle => 'Talk to the MGARH team';
  @override
  String get helpContactBody =>
      'Send us a support request and we will respond by email.';
  @override
  String get helpEmailSupport => 'Email support';
  @override
  String get helpFormTitle => 'Raise a support request';
  @override
  String get supportSubjectLabel => 'Subject';
  @override
  String get supportSubjectHint => 'What do you need help with?';
  @override
  String get supportMessageLabel => 'Message';
  @override
  String get supportMessageHint =>
      'Share the details, without passwords or OTPs.';
  @override
  String get supportSendButton => 'Send request';
  @override
  String get supportSuccessTitle => 'Request received';
  @override
  String get supportSuccessBody =>
      'Our team will review your request and reply by email.';
  @override
  String get supportLoginRequired =>
      'Sign in to raise a support request tied to your account.';

  @override
  String get privacyTitle => 'Privacy Policy';
  @override
  String get termsTitle => 'Terms & Conditions';
  @override
  String get legalPlaceholderNotice =>
      'IMPORTANT: This document is a Phase 1 placeholder. It has not been reviewed by legal counsel and must be replaced with approved legal text before MGARH is publicly launched.';

  @override
  String privacyBody() =>
      'MGARH is an Indian room rental marketplace that connects renters and property owners directly. This placeholder describes the intended privacy approach and is not approved legal advice.\n\n'
      'Information we collect: account details such as name, email address, mobile number, preferred language and account type; profile photos you choose to upload; property details supplied by owners; and support requests you submit.\n\n'
      'How we use information: to authenticate you, operate your dashboard, display approved property listings, respond to support requests, prevent abuse and comply with applicable Indian law. MGARH does not collect rent, security deposits or booking payments.\n\n'
      'What is public: only the public profile fields approved for display, such as your display name and account type, and approved property information. Private contact details are never published by default.\n\n'
      'Retention and security: Supabase Row Level Security policies restrict access to private records to their owner and trusted administrators. Verification documents are stored privately. Data is retained only as long as needed for the purposes above.\n\n'
      'Your choices: you may request correction or deletion of your account through support, subject to legal record-keeping obligations.\n\n'
      'This placeholder must be reviewed and approved before launch.';

  @override
  String termsBody() =>
      'These Terms & Conditions are a Phase 1 placeholder and are not legal advice. MGARH will publish approved terms before launch.\n\n'
      'Using MGARH: you must be legally able to enter a contract under Indian law. You are responsible for the accuracy of information you provide and for keeping your login credentials secure.\n\n'
      'Account types: MGARH offers renter, owner and administrator accounts. Public registration is limited to renter and owner accounts. Administrator access is granted only by trusted MGARH staff and must not be requested through public forms.\n\n'
      'Prohibited activity: impersonation, fraudulent listings, harassment, attempts to bypass authorization, uploading unlawful content, and misusing other users\u2019 information.\n\n'
      'Listings and communication: owners are responsible for property details. MGARH does not collect rent, deposits or booking payments, and does not act as a broker or guarantor. Renters and owners deal directly with each other.\n\n'
      'Suspension: MGARH may suspend accounts that violate these terms or applicable law. Suspended accounts cannot access protected dashboards.\n\n'
      'This placeholder must be reviewed and approved before launch.';

  @override
  String get adminOverview => 'Overview';
  @override
  String get adminSidebarDashboard => 'Dashboard';
  @override
  String get adminSidebarUsers => 'User management';
  @override
  String get adminSidebarProperties => 'Property moderation';
  @override
  String get adminSidebarVerifications => 'Owner verification';
  @override
  String get adminSidebarReports => 'Reports';
  @override
  String get adminSidebarNotifications => 'Notifications';
  @override
  String get adminSidebarAuditLogs => 'Audit logs';
  @override
  String get adminSidebarSettings => 'Admin settings';
  @override
  String get adminMetricUsers => 'Registered users';
  @override
  String get adminMetricPendingProperties => 'Pending properties';
  @override
  String get adminMetricPendingVerifications => 'Owner verifications';
  @override
  String get adminMetricOpenReports => 'Open reports';
  @override
  String get adminMetricsUnavailable =>
      'Live metrics require a configured Supabase project and an administrator role.';
  @override
  String get adminUsersTitle => 'User management';
  @override
  String get adminUsersEmpty => 'No user records are available.';
  @override
  String get adminPropertiesTitle => 'Property moderation';
  @override
  String get adminPropertiesEmpty => 'No properties are awaiting moderation.';
  @override
  String get adminVerificationsTitle => 'Owner verification';
  @override
  String get adminVerificationsEmpty =>
      'No owner verification submissions yet.';
  @override
  String get adminReportsTitle => 'Reports';
  @override
  String get adminReportsEmpty => 'No property reports have been filed.';
  @override
  String get adminAuditLogsTitle => 'Audit logs';
  @override
  String get adminAuditLogsEmpty =>
      'Audit records are written by trusted backend services only.';
  @override
  String get adminNotificationsTitle => 'Administrative notifications';
  @override
  String get adminNotificationsBody =>
      'Operational notifications will be delivered by trusted backend services.';
  @override
  String get adminSettingsTitle => 'Admin settings';
  @override
  String get adminSettingsBody =>
      'Global settings are restricted to trusted administrators and are not editable from the client in Phase 1.';
  @override
  String get adminProtectedNotice =>
      'Protected area. Access requires an administrator role on your profile.';
  @override
  String get adminAccessDeniedTitle => 'Administrator access required';
  @override
  String get adminAccessDeniedBody =>
      'Your account does not have administrator authorization for this panel.';
  @override
  String get adminClaimMissingBody =>
      'Administrator access is granted only through trusted backend tooling by setting your profile role. It cannot be requested from the app.';
  @override
  String get adminReadOnlyNotice =>
      'Phase 1 provides navigation foundations. Moderation actions are implemented in later phases with server-side audit logging.';

  @override
  String get footerTagline =>
      'A direct rental marketplace for rooms, PGs, flats and hostels across India.';
  @override
  String get footerQuickLinks => 'Quick links';
  @override
  String get footerForRenters => 'For renters';
  @override
  String get footerForOwners => 'For owners';
  @override
  String get footerLegal => 'Legal';
  @override
  String get footerContact => 'Contact';
  @override
  String get footerFindRooms => 'Find rooms';
  @override
  String get footerPostProperty => 'List a property';
  @override
  String get footerRenterDashboard => 'Renter dashboard';
  @override
  String get footerOwnerDashboard => 'Owner dashboard';
  @override
  String get footerCopyright => '\u00A9 2026 MGARH. All rights reserved.';
  @override
  String get footerMadeForIndia => 'Built for India';
  @override
  String get languageEnglish => 'English';
  @override
  String get languageHindi => 'Hindi';

  @override
  String get notificationsTitle => 'Notifications';
  @override
  String get notificationTapHint => 'Tap to open';
  @override
  String get notificationMarkRead => 'Mark as read';
  @override
  String get notificationsAllRead => 'All notifications marked as read.';

  @override
  String get signInRequired => 'Sign in required';
  @override
  String get signInRequiredBody =>
      'Create an account or sign in to continue with MGARH.';
  @override
  String get goToLogin => 'Go to login';
  @override
  String get ownerOnlyRoute => 'This area is available to owner accounts only.';
  @override
  String get renterOnlyRoute =>
      'This area is available to renter accounts only.';
  @override
  String get locationExternalNotice =>
      'Directions open in Google Maps outside MGARH.';
  @override
  String get secureOwnershipNotice =>
      'Access is enforced by Supabase Row Level Security policies, not just the interface.';
  @override
  String get profileIncompleteTitle => 'Complete your profile';
  @override
  String get profileIncompleteBody =>
      'Add the missing details so owners and renters can reach you.';

  // Phase 2: owner listing form ---------------------------------------------
  @override
  String get propertyFormAddTitle => 'Add a property';
  @override
  String get propertyFormEditTitle => 'Edit property';
  @override
  String get propertyFormSubtitle =>
      'Save a draft or submit the listing for moderation.';
  @override
  String get propertyTitleLabel => 'Listing title';
  @override
  String get propertyTitleHint => 'e.g. Sunny room near metro station';
  @override
  String get propertyDescriptionLabel => 'Description';
  @override
  String get propertyDescriptionHint =>
      'Describe the room, amenities, rules and nearby landmarks.';
  @override
  String get propertyImagesLabel => 'Photos';
  @override
  String get propertyImagesHint =>
      'Add up to 8 photos (JPEG, PNG or WebP, max 5 MB each).';
  @override
  String get propertyImagesAdd => 'Add photos';
  @override
  String get propertyImagesEmpty => 'No photos added yet.';
  @override
  String get propertyImagesLimit => 'You can add up to 8 photos.';
  @override
  String get propertyAvailableFromLabel => 'Available from';
  @override
  String get propertyAvailableFromNone => 'Not specified';
  @override
  String get propertySaveDraft => 'Save as draft';
  @override
  String get propertySubmitForReview => 'Submit for review';
  @override
  String get propertySavedDraft => 'Draft saved.';
  @override
  String get propertySubmittedForReview =>
      'Listing submitted for review. It will appear once approved.';
  @override
  String get propertyDeleted => 'Listing deleted.';
  @override
  String get propertyDeleteConfirmTitle => 'Delete listing?';
  @override
  String get propertyDeleteConfirmBody =>
      'This removes the listing and its uploaded photos permanently.';
  @override
  String get propertySubmitConfirmTitle => 'Submit for review?';
  @override
  String get propertySubmitConfirmBody =>
      'Your listing will be reviewed by an administrator before it goes live.';
  @override
  String get propertyUnderReviewNotice =>
      'This listing is under review and cannot be edited right now.';
  @override
  String get propertyImageRequired =>
      'Add at least one photo before submitting for review.';
  @override
  String get propertyAddressLineLabel => 'Address line (optional)';
  @override
  String get propertyLandmarkLabel => 'Landmark (optional)';
  @override
  String get propertyLocalityHint => 'e.g. Malviya Nagar';
  @override
  String get propertyCityHint => 'e.g. Jaipur';
  @override
  String get propertyStateHint => 'e.g. Rajasthan';
  @override
  String get propertyRentHint => 'Monthly rent in rupees';
  @override
  String get propertyDepositHint => 'Security deposit in rupees (optional)';
  @override
  String get propertyLatitudeLabel => 'Latitude (optional)';
  @override
  String get propertyLongitudeLabel => 'Longitude (optional)';
  @override
  String get propertyTitleInvalid =>
      'Title must be between 5 and 120 characters.';
  @override
  String get propertyDescriptionInvalid =>
      'Description must be between 20 and 4000 characters.';
  @override
  String get propertyRentInvalid =>
      'Enter a valid monthly rent between 100 and 1,00,00,000.';
  @override
  String get propertyDepositInvalid => 'Enter a valid deposit amount.';
  @override
  String get propertyCoordinatesInvalid =>
      'Enter both latitude and longitude, or leave both blank.';
  @override
  String get propertyImagesInvalid => 'Check the number of photos.';
  @override
  String get propertyTextInvalid => 'Check the length of this field.';
  @override
  String get propertyStatusDraft => 'Draft';
  @override
  String get propertyStatusPending => 'Under review';
  @override
  String get propertyStatusApproved => 'Live';
  @override
  String get propertyStatusRejected => 'Rejected';
  @override
  String get propertyStatusArchived => 'Archived';
  @override
  String get propertyStatusRented => 'Rented';
  @override
  String get propertyEditAction => 'Edit';
  @override
  String get propertySubmitAction => 'Submit for review';
  @override
  String get propertyRejectionReasonLabel => 'Reason';

  // Phase 2: owner verification --------------------------------------------
  @override
  String get ownerVerificationSubtitle =>
      'Submit identity documents to get the verified owner badge.';
  @override
  String get ownerVerificationStatusLabel => 'Verification status';
  @override
  String get ownerVerificationStatusNotSubmitted => 'Not submitted';
  @override
  String get ownerVerificationStatusPending => 'Under review';
  @override
  String get ownerVerificationStatusApproved => 'Approved';
  @override
  String get ownerVerificationStatusRejected => 'Rejected';
  @override
  String get ownerVerificationDocsLabel => 'Documents';
  @override
  String get ownerVerificationDocsHint =>
      'Upload 1–5 clear photos or PDFs of your ID proof (max 10 MB each).';
  @override
  String get ownerVerificationSubmit => 'Submit verification';
  @override
  String get ownerVerificationSubmitted =>
      'Verification documents submitted for review.';
  @override
  String get ownerVerificationNotesLabel => 'Reviewer notes';
  @override
  String get ownerVerificationResubmitHint =>
      'You can upload updated documents and resubmit.';
  @override
  String get ownerVerificationPendingNotice =>
      'Your documents are under review. We will notify you once a decision is made.';
  @override
  String get ownerVerificationApprovedNotice =>
      'Your owner verification is approved. Your listings show the verified badge.';
  @override
  String get ownerVerificationRejectedNotice =>
      'Your verification was rejected. Check the notes and resubmit updated documents.';
  @override
  String get ownerVerificationDocumentLabel => 'Verification document';
  @override
  String get ownerVerificationNoDocuments => 'No documents uploaded yet.';
  @override
  String get ownerVerificationUploadDocuments => 'Upload documents';

  // Phase 2: admin moderation -----------------------------------------------
  @override
  String get adminModerationNotice =>
      'Moderation actions run through trusted SQL RPCs, are rate limited and are written to the audit log.';
  @override
  String get adminApprove => 'Approve';
  @override
  String get adminReject => 'Reject';
  @override
  String get adminRejectTitle => 'Reject with reason';
  @override
  String get adminRejectReasonLabel => 'Reason';
  @override
  String get adminRejectReasonHint =>
      'Explain what needs to change (shown to the owner).';
  @override
  String get adminRejectReasonRequired =>
      'Enter a reason of at least 3 characters.';
  @override
  String get adminPropertyApproved => 'Listing approved and published.';
  @override
  String get adminPropertyRejected => 'Listing rejected.';
  @override
  String get adminVerificationApproved => 'Owner verification approved.';
  @override
  String get adminVerificationRejected => 'Owner verification rejected.';
  @override
  String get adminVerificationDocumentsTitle => 'Submitted documents';
  @override
  String get adminVerificationNoDocuments => 'No documents found.';
  @override
  String get adminViewDocument => 'View';
  @override
  String get adminDocumentOpenFailed => 'Could not open the document.';
  @override
  String get adminVerificationSubmittedAt => 'Submitted';
  @override
  String get adminBroadcastSubtitle =>
      'Send an in-app notification and push message to active users.';
  @override
  String get adminBroadcastTitleLabel => 'Notification title';
  @override
  String get adminBroadcastTitleHint => 'Short headline (3–100 characters)';
  @override
  String get adminBroadcastBodyLabel => 'Message';
  @override
  String get adminBroadcastBodyHint => 'Message body (3–500 characters)';
  @override
  String get adminBroadcastSend => 'Send notification';
  @override
  String get adminBroadcastConfirmTitle => 'Send to all active users?';
  @override
  String get adminBroadcastConfirmBody =>
      'Every active account receives this notification. This cannot be undone.';
  @override
  String adminBroadcastSent(int recipients, int delivered) =>
      'Sent to $recipients users ($delivered push delivered).';
  @override
  String get adminActionFailedNotice => 'The action could not be completed.';

  // Phase 2: account deletion ------------------------------------------------
  @override
  String get settingsDeleteAccount => 'Delete account';
  @override
  String get settingsDeleteAccountDescription =>
      'Permanently remove your account, listings and uploaded files.';
  @override
  String get settingsDeleteAccountConfirmTitle => 'Delete your account?';
  @override
  String get settingsDeleteAccountConfirmBody =>
      'This permanently deletes your profile, listings, photos and verification documents. This cannot be undone.';
  @override
  String get settingsDeleteAccountConfirmLabel => 'Delete permanently';
}
