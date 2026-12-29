import '../errors/app_exception.dart';
import '../utils/validator_errors.dart';
import 'app_localizations.dart';

class AppLocalizationsHi extends AppLocalizations {
  const AppLocalizationsHi();

  @override
  String get appName => 'MGARH';
  @override
  String get appTagline => 'किराये पर कमरा ढूंढें, घर बनाएं।';
  @override
  String get navHome => 'होम';
  @override
  String get navLogin => 'लॉगिन';
  @override
  String get navRegister => 'रजिस्टर';
  @override
  String get navLogout => 'लॉगआउट';
  @override
  String get navDashboard => 'डैशबोर्ड';
  @override
  String get navProfile => 'प्रोफ़ाइल';
  @override
  String get navSettings => 'सेटिंग्स';
  @override
  String get navHelpSupport => 'सहायता और समर्थन';
  @override
  String get navLanguage => 'भाषा';
  @override
  String get navNotifications => 'सूचनाएं';
  @override
  String get navAdmin => 'एडमिन';
  @override
  String get navProperties => 'प्रॉपर्टीज़';
  @override
  String get navBack => 'वापस';

  @override
  String get actionContinue => 'जारी रखें';
  @override
  String get actionNext => 'आगे';
  @override
  String get actionBack => 'पीछे';
  @override
  String get actionSkip => 'छोड़ें';
  @override
  String get actionGetStarted => 'शुरू करें';
  @override
  String get actionCancel => 'रद्द करें';
  @override
  String get actionSave => 'सेव करें';
  @override
  String get actionRetry => 'फिर कोशिश करें';
  @override
  String get actionClose => 'बंद करें';
  @override
  String get actionSearch => 'खोजें';
  @override
  String get actionSubmit => 'जमा करें';
  @override
  String get actionSend => 'भेजें';
  @override
  String get actionEdit => 'बदलें';
  @override
  String get actionDelete => 'हटाएं';
  @override
  String get actionViewAll => 'सभी देखें';
  @override
  String get actionViewDetails => 'विवरण देखें';
  @override
  String get actionContactOwner => 'मालिक से संपर्क करें';
  @override
  String get actionRefresh => 'रीफ़्रेश करें';
  @override
  String get actionChange => 'बदलें';
  @override
  String get actionUpload => 'अपलोड करें';
  @override
  String get actionRemove => 'हटाएं';
  @override
  String get actionConfirm => 'पुष्टि करें';
  @override
  String get loading => 'लोड हो रहा है…';
  @override
  String get optional => 'वैकल्पिक';
  @override
  String get comingSoon => 'जल्द आ रहा है';
  @override
  String get phase2ComingSoon => 'यह सुविधा फ़ेज़ 2 में आएगी।';
  @override
  String get phase3ComingSoon => 'यह सुविधा फ़ेज़ 3 में आएगी।';
  @override
  String get notAvailableYet => 'अभी उपलब्ध नहीं है';

  @override
  String get somethingWentWrong => 'कुछ गड़बड़ हो गई';
  @override
  String get tryAgain => 'कृपया फिर कोशिश करें।';
  @override
  String get noInternetTitle => 'इंटरनेट कनेक्शन नहीं है';
  @override
  String get noInternetBody =>
      'अपना कनेक्शन जांचें और फिर कोशिश करें। आपकी जानकारी सुरक्षित है।';
  @override
  String get permissionDeniedTitle => 'पहुंच अस्वीकृत';
  @override
  String get permissionDeniedBody => 'आपको यह कार्रवाई करने की अनुमति नहीं है।';
  @override
  String get sessionExpired =>
      'आपका सेशन समाप्त हो गया है। कृपया दोबारा लॉगिन करें।';
  @override
  String get unexpectedError => 'एक अनपेक्षित त्रुटि हुई।';
  @override
  String get serviceUnavailableTitle => 'सेवा उपलब्ध नहीं है';
  @override
  String get serviceUnavailableBody =>
      'सेवा अस्थायी रूप से उपलब्ध नहीं है। कृपया थोड़ी देर बाद कोशिश करें।';
  @override
  String get emptyStateTitle => 'अभी यहां कुछ नहीं है';
  @override
  String get unauthorizedTitle => 'आपके पास पहुंच नहीं है';
  @override
  String get unauthorizedBody =>
      'यह क्षेत्र प्रतिबंधित है। अनुमति वाले खाते से लॉगिन करें या होम पर लौटें।';
  @override
  String get goToHome => 'होम पर जाएं';
  @override
  String get notFoundTitle => 'पेज नहीं मिला';
  @override
  String get notFoundBody =>
      'आप जो पेज ढूंढ रहे हैं वह मौजूद नहीं है या हट गया है।';

  @override
  String get firebaseNotConfiguredTitle => 'Supabase सेटअप ज़रूरी है';
  @override
  String get firebaseNotConfiguredBody =>
      'MGARH अभी Supabase प्रोजेक्ट से जुड़ा नहीं है। असली प्रोजेक्ट क्रेडेंशियल जुड़ने तक लॉगिन, प्रोफ़ाइल और प्रॉपर्टी डेटा बंद रहेंगे।';
  @override
  String get firebaseNotConfiguredHint =>
      'MGARH_SUPABASE_URL और MGARH_SUPABASE_ANON_KEY को --dart-define से जोड़ें, supabase/migrations/0001_init.sql चलाएं और docs/SUPABASE_SETUP.md देखें।';
  @override
  String get firebaseAuthDisabledBanner =>
      'Supabase कॉन्फ़िगर नहीं है। लॉगिन और डेटा सुविधाएं बंद हैं।';
  @override
  String get firebaseInitFailedTitle => 'Supabase शुरू नहीं हो सका';

  @override
  String get fieldRequired => 'यह फ़ील्ड ज़रूरी है';
  @override
  String get invalidEmail => 'मान्य ईमेल पता दर्ज करें';
  @override
  String get invalidPhone => 'मान्य 10 अंकों का भारतीय मोबाइल नंबर दर्ज करें';
  @override
  String get weakPassword => 'कम से कम 8 अक्षर, जिनमें अक्षर और अंक हों';
  @override
  String get passwordMismatch => 'पासवर्ड मेल नहीं खाते';
  @override
  String get invalidName => 'अपना पूरा नाम दर्ज करें (2–80 अक्षर)';
  @override
  String get invalidPinCode => 'मान्य 6 अंकों का पिन कोड दर्ज करें';
  @override
  String get invalidOtp => '6 अंकों का कोड दर्ज करें';
  @override
  String get termsNotAccepted =>
      'जारी रखने के लिए नियम और गोपनीयता नीति स्वीकार करें';
  @override
  String get invalidRole => 'मान्य खाता प्रकार चुनें';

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
    AppErrorCode.authWrongPassword => 'ईमेल या पासवर्ड गलत है।',
    AppErrorCode.authEmailInUse => 'इस ईमेल से पहले से एक खाता मौजूद है।',
    AppErrorCode.authUserNotFound => 'इन विवरणों से कोई खाता नहीं मिला।',
    AppErrorCode.authWeakPassword => weakPassword,
    AppErrorCode.authTooManyRequests =>
      'बहुत अधिक प्रयास हुए। कुछ मिनट रुककर फिर कोशिश करें।',
    AppErrorCode.authInvalidVerificationCode =>
      'सत्यापन कोड गलत है या समाप्त हो गया है।',
    AppErrorCode.authPhoneInUse =>
      'यह मोबाइल नंबर पहले से किसी दूसरे खाते से जुड़ा है।',
    AppErrorCode.authAdminRegistrationBlocked =>
      'सार्वजनिक रजिस्ट्रेशन से एडमिन खाता नहीं बनाया जा सकता।',
    AppErrorCode.authAccountSuspended =>
      'यह खाता निलंबित है। सहायता से संपर्क करें।',
    AppErrorCode.authAccountDisabled =>
      'यह खाता बंद कर दिया गया है। सहायता से संपर्क करें।',
    AppErrorCode.authProfileMissing => 'आपकी खाता प्रोफ़ाइल नहीं मिली। दोबारा लॉगिन करने से पहले सहायता से संपर्क करें।',
    AppErrorCode.authOperationNotAllowed =>
      'MGARH के लिए यह लॉगिन तरीका सक्षम नहीं है। सहायता से संपर्क करें।',
    AppErrorCode.authRequiresRecentLogin =>
      'यह सुरक्षा-संवेदनशील बदलाव पूरा करने के लिए दोबारा लॉगिन करें।',
    AppErrorCode.authPhoneVerificationFailed =>
      'मोबाइल सत्यापन विफल रहा। नंबर जांचकर फिर कोशिश करें।',
    AppErrorCode.authSessionExpired => sessionExpired,
    AppErrorCode.authEmailNotVerified =>
      'आगे बढ़ने से पहले अपना ईमेल सत्यापित करें।',
    AppErrorCode.authRecaptchaFailed =>
      'मानव सत्यापन नहीं हो सका। पेज रीफ़्रेश करके फिर कोशिश करें।',
    AppErrorCode.authEmailSendFailed =>
      'अभी ईमेल नहीं भेजा जा सका। कुछ मिनट बाद फिर कोशिश करें।',
    AppErrorCode.authPasswordResetFailed =>
      'पासवर्ड अपडेट नहीं हो सका। नया रीसेट लिंक मंगाकर फिर कोशिश करें।',
    AppErrorCode.registrationIncomplete => 'खाता बन गया लेकिन प्रोफ़ाइल सेव नहीं हो सकी। सुरक्षित रूप से सेटअप पूरा करने के लिए सहायता से संपर्क करें।',
    AppErrorCode.networkUnavailable ||
    AppErrorCode.serviceUnavailable => noInternetBody,
    AppErrorCode.rateLimited =>
      'बहुत अधिक अनुरोध हुए। कुछ पल रुककर फिर कोशिश करें।',
    AppErrorCode.preconditionFailed =>
      'यह कार्रवाई अभी उपलब्ध नहीं है। रीफ़्रेश करके फिर कोशिश करें।',
    AppErrorCode.permissionDenied => permissionDeniedBody,
    AppErrorCode.documentNotFound => 'अनुरोधित रिकॉर्ड नहीं मिला।',
    AppErrorCode.invalidInput ||
    AppErrorCode.requiredField ||
    AppErrorCode.invalidData => 'कुछ जानकारी गायब या गलत है।',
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
      'केवल JPEG, PNG या WebP इमेज की अनुमति है।',
    AppErrorCode.storageTooLarge => 'यह फ़ाइल बहुत बड़ी है। छोटी फ़ाइल चुनें।',
    AppErrorCode.storageUploadFailed => 'अपलोड विफल रहा। कृपया फिर कोशिश करें।',
    AppErrorCode.storageDeleteFailed => 'फ़ाइल हटाई नहीं जा सकी।',
    AppErrorCode.adminClaimRequired => adminClaimMissingBody,
    AppErrorCode.adminActionFailed => 'प्रशासनिक कार्रवाई पूरी नहीं हो सकी।',
    AppErrorCode.conflict =>
      'यह रिकॉर्ड किसी और ने बदल दिया है। रीफ़्रेश करके फिर कोशिश करें।',
    AppErrorCode.unknown => somethingWentWrong,
  };

  @override
  String get onboardingOneTitle => 'अपना बेहतरीन कमरा खोजें';
  @override
  String get onboardingOneBody =>
      'पूरे भारत में कमरे, पीजी, फ्लैट और हॉस्टल देखें — किराया और लोकेशन की साफ जानकारी के साथ।';
  @override
  String get onboardingTwoTitle => 'सीधे मालिक से जुड़ें';
  @override
  String get onboardingTwoBody =>
      'कोई बिचौलिया नहीं, कोई छिपा शुल्क नहीं। MGARH आपको सीधे प्रॉपर्टी मालिक तक पहुंचाता है।';
  @override
  String get onboardingThreeTitle => 'हर किराया, एक ही जगह';
  @override
  String get onboardingThreeBody =>
      'शहर, प्रॉपर्टी प्रकार और बजट के अनुसार छांटें और अपने लिए सही जगह चुनें।';
  @override
  String get onboardingFourTitle => 'अपनी किराये की यात्रा संभालें';
  @override
  String get onboardingFourBody =>
      'पसंदीदा सेव करें, बुकिंग अनुरोध भेजें और हर अपडेट एक ही जगह रखें।';

  @override
  String get heroEyebrow => 'पूरे भारत में किराये';
  @override
  String get heroTitle => 'ऐसा कमरा खोजें जो घर जैसा लगे।';
  @override
  String get heroSubtitle =>
      'कमरे, पीजी, फ्लैट और हॉस्टल की स्वीकृत लिस्टिंग खोजें — और सीधे मालिक से बात करें।';
  @override
  String get searchCityLabel => 'शहर';
  @override
  String get searchCityHint => 'शहर या इलाके से खोजें';
  @override
  String get propertyTypeLabel => 'प्रॉपर्टी प्रकार';
  @override
  String get anyPropertyType => 'कोई भी प्रकार';
  @override
  String get maxMonthlyRentLabel => 'मासिक बजट';
  @override
  String get popularCitiesTitle => 'लोकप्रिय शहर';
  @override
  String get featuredPropertiesTitle => 'फ़ीचर्ड प्रॉपर्टीज़';
  @override
  String get latestPropertiesTitle => 'नई प्रॉपर्टीज़';
  @override
  String get browseByCategory => 'श्रेणी के अनुसार देखें';
  @override
  String get noPropertiesTitle => 'अभी कोई प्रॉपर्टी नहीं';
  @override
  String get noPropertiesBody =>
      'मालिकों द्वारा स्वीकृत लिस्टिंग यहां दिखेंगी। MGARH कभी नमूना या नकली प्रॉपर्टी नहीं दिखाता।';
  @override
  String get noPropertiesSearchBody =>
      'इन फ़िल्टर से कोई स्वीकृत लिस्टिंग नहीं मिली। दूसरा शहर या बजट आज़माएं।';
  @override
  String get categoryRoom => 'कमरा';
  @override
  String get categoryPg => 'पीजी';
  @override
  String get categoryFlat => 'फ्लैट';
  @override
  String get categoryHostel => 'हॉस्टल';
  @override
  String get categoryRoomPlural => 'कमरे';
  @override
  String get categoryPgPlural => 'पीजी';
  @override
  String get categoryFlatPlural => 'फ्लैट';
  @override
  String get categoryHostelPlural => 'हॉस्टल';

  @override
  String get loginTitle => 'वापसी पर स्वागत है';
  @override
  String get loginSubtitle =>
      'अपनी किराये की यात्रा जारी रखने के लिए लॉगिन करें।';
  @override
  String get loginWithEmailTab => 'ईमेल';
  @override
  String get loginWithPhoneTab => 'मोबाइल OTP';
  @override
  String get emailLabel => 'ईमेल पता';
  @override
  String get emailHint => 'you@example.com';
  @override
  String get passwordLabel => 'पासवर्ड';
  @override
  String get passwordHint => 'अपना पासवर्ड दर्ज करें';
  @override
  String get confirmPasswordLabel => 'पासवर्ड दोबारा';
  @override
  String get fullNameLabel => 'पूरा नाम';
  @override
  String get fullNameHint => 'जैसा आपकी आईडी में है';
  @override
  String get mobileLabel => 'मोबाइल नंबर';
  @override
  String get mobileHint => '10 अंकों का मोबाइल नंबर';
  @override
  String get preferredLanguageLabel => 'पसंदीदा भाषा';
  @override
  String get userRoleLabel => 'मैं हूं';
  @override
  String get showPassword => 'पासवर्ड दिखाएं';
  @override
  String get hidePassword => 'पासवर्ड छिपाएं';
  @override
  String get forgotPassword => 'पासवर्ड भूल गए?';
  @override
  String get loginButton => 'लॉगिन करें';
  @override
  String get loginWithOtpButton => 'OTP भेजें';
  @override
  String get noAccountPrompt => 'MGARH पर नए हैं?';
  @override
  String get createAccount => 'खाता बनाएं';
  @override
  String get haveAccountPrompt => 'पहले से खाता है?';
  @override
  String get loginWithAnotherAccount => 'दूसरे खाते से लॉगिन करें';
  @override
  String get logoutConfirmTitle => 'MGARH से लॉगआउट करें?';
  @override
  String get logoutConfirmBody =>
      'अपने डैशबोर्ड तक पहुंचने के लिए दोबारा पहचान सत्यापित करनी होगी।';
  @override
  String get signedOutSuccess => 'आप लॉगआउट हो गए हैं।';
  @override
  String get accountSuspendedTitle => 'खाता निलंबित';
  @override
  String get accountSuspendedBody =>
      'यह MGARH खाता निलंबित है। समस्या हल करने के लिए सहायता से संपर्क करें।';
  @override
  String get adminPublicRegistrationBlocked =>
      'एडमिन खाते केवल MGARH बनाता है। सार्वजनिक रजिस्ट्रेशन केवल रेंटर और ओनर के लिए है।';

  @override
  String get registerTitle => 'अपना MGARH खाता बनाएं';
  @override
  String get registerSubtitle =>
      'किराये की जगह ढूंढने के लिए रेंटर के रूप में जुड़ें, या प्रॉपर्टी लिस्ट करने के लिए ओनर के रूप में।';
  @override
  String get roleRenter => 'रेंटर';
  @override
  String get roleOwner => 'ओनर';
  @override
  String get roleRenterDescription => 'मुझे किराये पर जगह चाहिए';
  @override
  String get roleOwnerDescription => 'मुझे अपनी प्रॉपर्टी लिस्ट करनी है';
  @override
  String get passwordStrengthHint =>
      'कम से कम 8 अक्षर, जिनमें अक्षर और अंक हों।';
  @override
  String get termsPrefix => 'मैं सहमत हूं ';
  @override
  String get termsLink => 'नियम और शर्तें';
  @override
  String get andWord => 'और';
  @override
  String get privacyLink => 'गोपनीयता नीति';
  @override
  String get registerButton => 'खाता बनाएं';
  @override
  String get registrationSuccessTitle => 'खाता बन गया';
  @override
  String get registrationSuccessBody =>
      'आपका MGARH खाता तैयार है। अब आप प्रॉपर्टी खोज सकते हैं या अपनी लिस्ट कर सकते हैं।';
  @override
  String get emailVerificationSent =>
      'हमने आपके ईमेल पते पर सत्यापन लिंक भेजा है।';
  @override
  String get accountCreated => 'आपका खाता बन गया है।';

  @override
  String get otpTitle => 'अपना मोबाइल नंबर सत्यापित करें';
  @override
  String otpSubtitle(String phone) => 'हमने $phone पर 6 अंकों का कोड भेजा है।';
  @override
  String get otpCodeLabel => 'सत्यापन कोड';
  @override
  String get otpResendButton => 'कोड दोबारा भेजें';
  @override
  String otpResendIn(int seconds) => '$seconds सेकंड में दोबारा भेजें';
  @override
  String get otpChangeNumber => 'नंबर बदलें';
  @override
  String get otpVerifyButton => 'सत्यापित करें और आगे बढ़ें';
  @override
  String get otpSentMessage => 'सत्यापन कोड भेजा गया।';
  @override
  String get otpVerifiedMessage => 'मोबाइल नंबर सत्यापित हो गया।';
  @override
  String get otpAutoVerificationHint =>
      'Android पर MGARH कोड अपने आप पहचान सकता है।';
  @override
  String get phoneVerifiedBadge => 'फ़ोन सत्यापित';
  @override
  String get linkPhoneTitle => 'अपना मोबाइल नंबर जोड़ें';
  @override
  String get linkPhoneSubtitle =>
      'सत्यापित मोबाइल नंबर जोड़ें ताकि ओनर और रेंटर आपके खाते पर भरोसा कर सकें।';

  @override
  String get forgotPasswordTitle => 'अपना पासवर्ड रीसेट करें';
  @override
  String get forgotPasswordSubtitle =>
      'MGARH में रजिस्टर्ड ईमेल दर्ज करें, हम सुरक्षित रीसेट लिंक भेजेंगे।';
  @override
  String get sendResetLink => 'रीसेट लिंक भेजें';
  @override
  String get resetEmailSentTitle => 'अपना इनबॉक्स देखें';
  @override
  String get resetEmailSentBody =>
      'अगर इस ईमेल से MGARH खाता है, तो पासवर्ड रीसेट लिंक भेजा गया है। न मिले तो स्पैम फ़ोल्डर देखें।';
  @override
  String get resetPasswordTitle => 'नया पासवर्ड सेट करें';
  @override
  String get resetPasswordSubtitle =>
      'अपने MGARH खाते के लिए एक मजबूत पासवर्ड चुनें।';
  @override
  String get resetPasswordAction => 'पासवर्ड अपडेट करें';
  @override
  String get resetPasswordSuccess =>
      'आपका पासवर्ड अपडेट हो गया। नए पासवर्ड से लॉगिन करें।';
  @override
  String get resetLinkInvalidTitle => 'रीसेट लिंक अमान्य या समाप्त हो गया है';
  @override
  String get resetLinkInvalidBody =>
      'अपने ईमेल से नवीनतम पासवर्ड रीसेट लिंक खोलें, या नया लिंक मंगाएं।';
  @override
  String get requestNewResetLink => 'नया लिंक मंगाएं';
  @override
  String get backToLogin => 'लॉगिन पर लौटें';

  @override
  String welcomeUser(String name) => 'स्वागत है, $name';
  @override
  String get renterDashboardTitle => 'रेंटर डैशबोर्ड';
  @override
  String get renterDashboardSubtitle =>
      'खोजें, शॉर्टलिस्ट करें और अपनी किराये की यात्रा संभालें।';
  @override
  String get ownerDashboardTitle => 'ओनर डैशबोर्ड';
  @override
  String get ownerDashboardSubtitle =>
      'अपनी लिस्टिंग संभालें और रेंटर से जुड़ें।';
  @override
  String get adminDashboardTitle => 'एडमिन डैशबोर्ड';
  @override
  String get adminDashboardSubtitle =>
      'लिस्टिंग मॉडरेट करें, ओनर सत्यापित करें और MGARH को भरोसेमंद रखें।';
  @override
  String get dashboardSearchProperties => 'प्रॉपर्टी खोजें';
  @override
  String get dashboardSearchPropertiesHint =>
      'स्वीकृत कमरे, पीजी, फ्लैट और हॉस्टल देखें।';
  @override
  String get dashboardFavorites => 'पसंदीदा';
  @override
  String get dashboardBookings => 'बुकिंग अनुरोध';
  @override
  String get dashboardNotifications => 'सूचनाएं';
  @override
  String get dashboardSettings => 'सेटिंग्स';
  @override
  String get dashboardHelp => 'सहायता और समर्थन';
  @override
  String get dashboardMyProperties => 'मेरी प्रॉपर्टीज़';
  @override
  String get dashboardAddProperty => 'प्रॉपर्टी जोड़ें';
  @override
  String get dashboardBookingManagement => 'बुकिंग प्रबंधन';
  @override
  String get dashboardVerification => 'ओनर सत्यापन';
  @override
  String get dashboardMyProfile => 'मेरी प्रोफ़ाइल';
  @override
  String get dashboardAccountSecurity => 'खाता और सुरक्षा';
  @override
  String get noNotificationsTitle => 'अभी कोई सूचना नहीं';
  @override
  String get noNotificationsBody => 'खाते और बुकिंग अपडेट यहां दिखेंगे।';
  @override
  String get noFavoritesTitle => 'कोई पसंदीदा सेव नहीं';
  @override
  String get noFavoritesBody =>
      'किसी प्रॉपर्टी के विवरण पेज से सेव करें, वह यहां दिखेगी।';
  @override
  String get noBookingsTitle => 'कोई बुकिंग अनुरोध नहीं';
  @override
  String get noBookingsBody => 'आपके भेजे या मिले बुकिंग अनुरोध यहां दिखेंगे।';
  @override
  String get noMyPropertiesTitle => 'कोई प्रॉपर्टी लिस्ट नहीं';
  @override
  String get noMyPropertiesBody =>
      'अपनी पहली प्रॉपर्टी फ़ेज़ 2 में जोड़ें, या लिस्टिंग लाइव होने पर देखें।';
  @override
  String get favoritesComingSoon =>
      'पसंदीदा सुविधा फ़ेज़ 2 में लाइव लिस्टिंग से जोड़ी जा रही है।';
  @override
  String get bookingsComingSoon =>
      'बुकिंग अनुरोध फ़ेज़ 3 के लिए नियोजित हैं और अभी सक्रिय नहीं हैं।';
  @override
  String get accountRoleFixedNotice =>
      'सुरक्षा के लिए आपका खाता प्रकार तय है। सुधार चाहिए तो सहायता से संपर्क करें।';

  @override
  String get profileTitle => 'मेरी प्रोफ़ाइल';
  @override
  String get profileAccountInformation => 'खाता जानकारी';
  @override
  String get profileMemberSince => 'सदस्यता शुरू';
  @override
  String get profileEmailVerified => 'ईमेल सत्यापित';
  @override
  String get profilePhoneVerified => 'मोबाइल सत्यापित';
  @override
  String get profileVerified => 'सत्यापित';
  @override
  String get profileNotVerified => 'सत्यापित नहीं';
  @override
  String get profileChangePhoto => 'फ़ोटो बदलें';
  @override
  String get profileRemovePhoto => 'फ़ोटो हटाएं';
  @override
  String get profilePhotoUpdated => 'प्रोफ़ाइल फ़ोटो अपडेट हो गई।';
  @override
  String get profileUpdatedSuccess => 'प्रोफ़ाइल अपडेट हो गई।';
  @override
  String get profileEditTitle => 'प्रोफ़ाइल बदलें';
  @override
  String get profileEmailManaged =>
      'खाता सुरक्षा के लिए ईमेल बदलाव MGARH सहायता संभालती है।';
  @override
  String get profileRoleManaged =>
      'सुरक्षा नियमों के कारण ऐप से खाता प्रकार नहीं बदला जा सकता।';
  @override
  String get profileMobileManaged =>
      'प्रोफ़ाइल पर दिखाने के लिए मोबाइल नंबर सत्यापित करें।';
  @override
  String get profileAccountStatus => 'खाता स्थिति';
  @override
  String get accountStatusActive => 'सक्रिय';
  @override
  String get accountStatusPending => 'सत्यापन लंबित';
  @override
  String get accountStatusSuspended => 'निलंबित';
  @override
  String get accountStatusDeactivated => 'निष्क्रिय';
  @override
  String get accountInfoNote =>
      'निजी खाता जानकारी केवल आपको और अधिकृत MGARH एडमिन को दिखती है।';

  @override
  String get settingsTitle => 'सेटिंग्स';
  @override
  String get settingsAppearance => 'दिखावट';
  @override
  String get settingsThemeLight => 'लाइट';
  @override
  String get settingsThemeDark => 'डार्क';
  @override
  String get settingsThemeSystem => 'सिस्टम';
  @override
  String get settingsLanguage => 'भाषा';
  @override
  String get settingsNotifications => 'सूचनाएं';
  @override
  String get settingsNotificationsDescription =>
      'इस डिवाइस पर खाते और बुकिंग अपडेट पाएं।';
  @override
  String get settingsAccount => 'खाता';
  @override
  String get settingsLegal => 'कानूनी';
  @override
  String get settingsLanguageUpdated => 'भाषा अपडेट हो गई।';
  @override
  String get settingsSaved => 'सेटिंग्स सेव हो गईं।';
  @override
  String get settingsNotificationPermissionDenied =>
      'सूचना अनुमति नहीं मिली। आप इसे सिस्टम सेटिंग्स में चालू कर सकते हैं।';
  @override
  String get settingsNotificationPermissionGranted =>
      'इस डिवाइस पर सूचनाएं चालू हैं।';
  @override
  String get settingsVersion => 'ऐप संस्करण';

  @override
  String get propertyPerMonth => '/ माह';
  @override
  String get propertyDeposit => 'डिपॉज़िट';
  @override
  String get propertyFurnished => 'फर्निश्ड';
  @override
  String get propertyUnfurnished => 'बिना फर्निशिंग';
  @override
  String get propertySemiFurnished => 'सेमी-फर्निश्ड';
  @override
  String get propertyAvailableFrom => 'उपलब्धता से';
  @override
  String get propertyOwnerVerified => 'सत्यापित मालिक';
  @override
  String get propertyCategory => 'श्रेणी';
  @override
  String get shareProperty => 'शेयर करें';
  @override
  String get directions => 'दिशा-निर्देश';
  @override
  String get searchResultsTitle => 'खोज परिणाम';
  @override
  String searchResultsCount(int count) => '$count प्रॉपर्टी मिलीं';
  @override
  String get noSearchResultsTitle => 'कोई मेल खाती प्रॉपर्टी नहीं';
  @override
  String get cityLabel => 'शहर';
  @override
  String get stateLabel => 'राज्य';
  @override
  String get localityLabel => 'इलाका';
  @override
  String get pinCodeLabel => 'पिन कोड';
  @override
  String get addressLabel => 'पता';
  @override
  String get landmarkLabel => 'लैंडमार्क';
  @override
  String get monthlyRentLabel => 'मासिक किराया';
  @override
  String get depositLabel => 'सुरक्षा जमा';

  @override
  String get helpTitle => 'सहायता और समर्थन';
  @override
  String get helpSubtitle => 'आम सवालों के जवाब, और MGARH टीम से सीधा संपर्क।';
  @override
  String get helpFaqTitle => 'अक्सर पूछे जाने वाले प्रश्न';
  @override
  String get helpFaqOneQuestion => 'मैं प्रॉपर्टी मालिक से कैसे संपर्क करूं?';
  @override
  String get helpFaqOneAnswer =>
      'प्रॉपर्टी संपर्क विवरण फ़ेज़ 2 में लाइव होने पर साझा किए जाएंगे। MGARH किराया, डिपॉज़िट या बुकिंग शुल्क नहीं लेता।';
  @override
  String get helpFaqTwoQuestion => 'मुझे प्रॉपर्टी क्यों नहीं दिख रही?';
  @override
  String get helpFaqTwoAnswer =>
      'MGARH केवल स्वीकृत, असली लिस्टिंग दिखाता है। जब ओनर प्रॉपर्टी प्रकाशित करते हैं और मॉडरेटर स्वीकृति देते हैं, तब वे खोज में दिखती हैं।';
  @override
  String get helpFaqThreeQuestion => 'क्या मैं अपना खाता प्रकार बदल सकता हूं?';
  @override
  String get helpFaqThreeAnswer =>
      'सुरक्षा के लिए खाता प्रकार सुरक्षित हैं। गलत प्रकार से खाता बना हो तो सहायता से संपर्क करें।';
  @override
  String get helpContactTitle => 'MGARH टीम से बात करें';
  @override
  String get helpContactBody =>
      'हमें सहायता अनुरोध भेजें, हम ईमेल से जवाब देंगे।';
  @override
  String get helpEmailSupport => 'ईमेल सहायता';
  @override
  String get helpFormTitle => 'सहायता अनुरोध दर्ज करें';
  @override
  String get supportSubjectLabel => 'विषय';
  @override
  String get supportSubjectHint => 'आपको किस चीज़ में मदद चाहिए?';
  @override
  String get supportMessageLabel => 'संदेश';
  @override
  String get supportMessageHint => 'विवरण साझा करें, पासवर्ड या OTP नहीं।';
  @override
  String get supportSendButton => 'अनुरोध भेजें';
  @override
  String get supportSuccessTitle => 'अनुरोध मिल गया';
  @override
  String get supportSuccessBody =>
      'हमारी टीम अनुरोध की समीक्षा कर ईमेल से जवाब देगी।';
  @override
  String get supportLoginRequired =>
      'अपने खाते से जुड़ा सहायता अनुरोध भेजने के लिए लॉगिन करें।';

  @override
  String get privacyTitle => 'गोपनीयता नीति';
  @override
  String get termsTitle => 'नियम और शर्तें';
  @override
  String get legalPlaceholderNotice =>
      'महत्वपूर्ण: यह दस्तावेज़ फ़ेज़ 1 का प्लेसहोल्डर है। कानूनी सलाहकार द्वारा इसकी समीक्षा नहीं हुई है और MGARH के सार्वजनिक लॉन्च से पहले इसे स्वीकृत कानूनी पाठ से बदलना ज़रूरी है।';

  @override
  String privacyBody() =>
      'MGARH एक भारतीय रूम रेंटल मार्केटप्लेस है जो रेंटर और प्रॉपर्टी मालिकों को सीधे जोड़ता है। यह प्लेसहोल्डर इच्छित गोपनीयता दृष्टिकोण बताता है और स्वीकृत कानूनी सलाह नहीं है।\n\n'
      'हम कौन सी जानकारी लेते हैं: नाम, ईमेल, मोबाइल नंबर, पसंदीदा भाषा और खाता प्रकार जैसी खाता जानकारी; आपकी अपलोड की गई प्रोफ़ाइल फ़ोटो; ओनर द्वारा दी गई प्रॉपर्टी जानकारी; और आपके सहायता अनुरोध।\n\n'
      'जानकारी का उपयोग: आपको प्रमाणित करने, आपका डैशबोर्ड चलाने, स्वीकृत लिस्टिंग दिखाने, सहायता अनुरोधों का जवाब देने, दुरुपयोग रोकने और लागू भारतीय कानून का पालन करने के लिए। MGARH किराया, सुरक्षा जमा या बुकिंग भुगतान नहीं लेता।\n\n'
      'क्या सार्वजनिक है: केवल प्रदर्शन के लिए स्वीकृत सार्वजनिक प्रोफ़ाइल फ़ील्ड, जैसे प्रदर्शित नाम और खाता प्रकार, तथा स्वीकृत प्रॉपर्टी जानकारी। निजी संपर्क विवरण डिफ़ॉल्ट रूप से प्रकाशित नहीं होते।\n\n'
      'सुरक्षा: Supabase Row Level Security नीतियां निजी रिकॉर्ड तक पहुंच केवल उनके मालिक और विश्वसनीय एडमिन तक सीमित करती हैं। सत्यापन दस्तावेज़ निजी रूप से संग्रहीत होते हैं।\n\n'
      'आपके विकल्प: कानूनी रिकॉर्ड-कीपिंग दायित्वों के अधीन, आप सहायता के माध्यम से सुधार या खाता हटाने का अनुरोध कर सकते हैं।\n\n'
      'लॉन्च से पहले इस प्लेसहोल्डर की समीक्षा और स्वीकृति आवश्यक है।';

  @override
  String termsBody() =>
      'ये नियम और शर्तें फ़ेज़ 1 का प्लेसहोल्डर हैं और कानूनी सलाह नहीं हैं। MGARH लॉन्च से पहले स्वीकृत शर्तें प्रकाशित करेगा।\n\n'
      'MGARH का उपयोग: भारतीय कानून के तहत अनुबंध करने की आपकी कानूनी योग्यता होनी चाहिए। आपके द्वारा दी गई जानकारी की सटीकता और लॉगिन क्रेडेंशियल की सुरक्षा आपकी जिम्मेदारी है।\n\n'
      'खाता प्रकार: MGARH रेंटर, ओनर और एडमिन खाते देता है। सार्वजनिक रजिस्ट्रेशन केवल रेंटर और ओनर के लिए है। एडमिन पहुंच केवल विश्वसनीय MGARH कर्मचारी देते हैं और सार्वजनिक फ़ॉर्म से इसका अनुरोध नहीं किया जा सकता।\n\n'
      'निषिद्ध गतिविधि: पहचान की नकल, धोखाधड़ी वाली लिस्टिंग, उत्पीड़न, अनुमति तोड़ने के प्रयास, अवैध सामग्री अपलोड करना और दूसरों की जानकारी का दुरुपयोग।\n\n'
      'लिस्टिंग और संवाद: प्रॉपर्टी विवरण की जिम्मेदारी ओनर की है। MGARH किराया, डिपॉज़िट या बुकिंग भुगतान नहीं लेता और ब्रोकर या गारंटर की भूमिका नहीं निभाता। रेंटर और ओनर सीधे एक-दूसरे से व्यवहार करते हैं।\n\n'
      'निलंबन: इन शर्तों या लागू कानून का उल्लंघन करने वाले खातों को MGARH निलंबित कर सकता है। निलंबित खाते संरक्षित डैशबोर्ड तक नहीं पहुंच सकते।\n\n'
      'लॉन्च से पहले इस प्लेसहोल्डर की समीक्षा और स्वीकृति आवश्यक है।';

  @override
  String get adminOverview => 'अवलोकन';
  @override
  String get adminSidebarDashboard => 'डैशबोर्ड';
  @override
  String get adminSidebarUsers => 'यूज़र प्रबंधन';
  @override
  String get adminSidebarProperties => 'प्रॉपर्टी मॉडरेशन';
  @override
  String get adminSidebarVerifications => 'ओनर सत्यापन';
  @override
  String get adminSidebarReports => 'रिपोर्ट';
  @override
  String get adminSidebarNotifications => 'सूचनाएं';
  @override
  String get adminSidebarAuditLogs => 'ऑडिट लॉग';
  @override
  String get adminSidebarSettings => 'एडमिन सेटिंग्स';
  @override
  String get adminMetricUsers => 'पंजीकृत यूज़र';
  @override
  String get adminMetricPendingProperties => 'लंबित प्रॉपर्टीज़';
  @override
  String get adminMetricPendingVerifications => 'ओनर सत्यापन';
  @override
  String get adminMetricOpenReports => 'खुली रिपोर्ट';
  @override
  String get adminMetricsUnavailable =>
      'लाइव मेट्रिक्स के लिए कॉन्फ़िगर किया Supabase प्रोजेक्ट और एडमिन रोल ज़रूरी है।';
  @override
  String get adminUsersTitle => 'यूज़र प्रबंधन';
  @override
  String get adminUsersEmpty => 'कोई यूज़र रिकॉर्ड उपलब्ध नहीं।';
  @override
  String get adminPropertiesTitle => 'प्रॉपर्टी मॉडरेशन';
  @override
  String get adminPropertiesEmpty => 'मॉडरेशन के लिए कोई प्रॉपर्टी लंबित नहीं।';
  @override
  String get adminVerificationsTitle => 'ओनर सत्यापन';
  @override
  String get adminVerificationsEmpty => 'अभी कोई ओनर सत्यापन सबमिशन नहीं।';
  @override
  String get adminReportsTitle => 'रिपोर्ट';
  @override
  String get adminReportsEmpty => 'कोई प्रॉपर्टी रिपोर्ट दर्ज नहीं हुई।';
  @override
  String get adminAuditLogsTitle => 'ऑडिट लॉग';
  @override
  String get adminAuditLogsEmpty =>
      'ऑडिट रिकॉर्ड केवल विश्वसनीय बैकएंड सेवाएं लिखती हैं।';
  @override
  String get adminNotificationsTitle => 'प्रशासनिक सूचनाएं';
  @override
  String get adminNotificationsBody =>
      'ऑपरेशनल सूचनाएं विश्वसनीय बैकएंड सेवाओं द्वारा भेजी जाएंगी।';
  @override
  String get adminSettingsTitle => 'एडमिन सेटिंग्स';
  @override
  String get adminSettingsBody =>
      'वैश्विक सेटिंग्स केवल विश्वसनीय एडमिन तक सीमित हैं और फ़ेज़ 1 में क्लाइंट से संपादन योग्य नहीं हैं।';
  @override
  String get adminProtectedNotice =>
      'संरक्षित क्षेत्र। पहुंच के लिए आपकी प्रोफ़ाइल पर एडमिन रोल ज़रूरी है।';
  @override
  String get adminAccessDeniedTitle => 'एडमिन पहुंच ज़रूरी';
  @override
  String get adminAccessDeniedBody =>
      'इस पैनल के लिए आपके खाते को एडमिन अनुमति नहीं है।';
  @override
  String get adminClaimMissingBody =>
      'एडमिन अनुमति केवल विश्वसनीय बैकएंड टूलिंग द्वारा प्रोफ़ाइल रोल सेट करके दी जाती है। ऐप से इसका अनुरोध नहीं किया जा सकता।';
  @override
  String get adminReadOnlyNotice =>
      'फ़ेज़ 1 नेविगेशन आधार देता है। मॉडरेशन कार्रवाइयां बाद के फ़ेज़ में सर्वर-साइड ऑडिट लॉगिंग के साथ लागू होंगी।';

  @override
  String get footerTagline =>
      'पूरे भारत में कमरों, पीजी, फ्लैट और हॉस्टल के लिए सीधा किराया मार्केटप्लेस।';
  @override
  String get footerQuickLinks => 'त्वरित लिंक';
  @override
  String get footerForRenters => 'रेंटर के लिए';
  @override
  String get footerForOwners => 'ओनर के लिए';
  @override
  String get footerLegal => 'कानूनी';
  @override
  String get footerContact => 'संपर्क';
  @override
  String get footerFindRooms => 'कमरे खोजें';
  @override
  String get footerPostProperty => 'प्रॉपर्टी लिस्ट करें';
  @override
  String get footerRenterDashboard => 'रेंटर डैशबोर्ड';
  @override
  String get footerOwnerDashboard => 'ओनर डैशबोर्ड';
  @override
  String get footerCopyright => '\u00A9 2026 MGARH. सभी अधिकार सुरक्षित।';
  @override
  String get footerMadeForIndia => 'भारत के लिए बनाया गया';
  @override
  String get languageEnglish => 'अंग्रेज़ी';
  @override
  String get languageHindi => 'हिंदी';

  @override
  String get notificationsTitle => 'सूचनाएं';
  @override
  String get notificationTapHint => 'खोलने के लिए टैप करें';
  @override
  String get notificationMarkRead => 'पढ़ा हुआ चिह्नित करें';
  @override
  String get notificationsAllRead => 'सभी सूचनाएं पढ़ी हुई चिह्नित हुईं।';

  @override
  String get signInRequired => 'लॉगिन ज़रूरी है';
  @override
  String get signInRequiredBody =>
      'MGARH जारी रखने के लिए खाता बनाएं या लॉगिन करें।';
  @override
  String get goToLogin => 'लॉगिन पर जाएं';
  @override
  String get ownerOnlyRoute => 'यह क्षेत्र केवल ओनर खातों के लिए है।';
  @override
  String get renterOnlyRoute => 'यह क्षेत्र केवल रेंटर खातों के लिए है।';
  @override
  String get locationExternalNotice =>
      'दिशा-निर्देश MGARH के बाहर Google Maps में खुलेंगे।';
  @override
  String get secureOwnershipNotice =>
      'पहुंच केवल इंटरफ़ेस से नहीं, Supabase Row Level Security नीतियों से लागू होती है।';
  @override
  String get profileIncompleteTitle => 'अपनी प्रोफ़ाइल पूरी करें';
  @override
  String get profileIncompleteBody =>
      'बाकी विवरण जोड़ें ताकि ओनर और रेंटर आपसे संपर्क कर सकें।';

  // Phase 2: owner listing form ---------------------------------------------
  @override
  String get propertyFormAddTitle => 'प्रॉपर्टी जोड़ें';
  @override
  String get propertyFormEditTitle => 'प्रॉपर्टी संपादित करें';
  @override
  String get propertyFormSubtitle =>
      'ड्राफ़्ट सेव करें या लिस्टिंग समीक्षा के लिए भेजें।';
  @override
  String get propertyTitleLabel => 'लिस्टिंग शीर्षक';
  @override
  String get propertyTitleHint => 'जैसे: मेट्रो स्टेशन के पास धूप वाला कमरा';
  @override
  String get propertyDescriptionLabel => 'विवरण';
  @override
  String get propertyDescriptionHint =>
      'कमरा, सुविधाएं, नियम और आस-पास के लैंडमार्क बताएं।';
  @override
  String get propertyImagesLabel => 'फ़ोटो';
  @override
  String get propertyImagesHint =>
      'अधिकतम 8 फ़ोटो जोड़ें (JPEG, PNG या WebP, हर एक अधिकतम 5 MB)।';
  @override
  String get propertyImagesAdd => 'फ़ोटो जोड़ें';
  @override
  String get propertyImagesEmpty => 'अभी कोई फ़ोटो नहीं जोड़ी गई।';
  @override
  String get propertyImagesLimit => 'आप अधिकतम 8 फ़ोटो जोड़ सकते हैं।';
  @override
  String get propertyAvailableFromLabel => 'उपलब्धता तिथि';
  @override
  String get propertyAvailableFromNone => 'तय नहीं';
  @override
  String get propertySaveDraft => 'ड्राफ़्ट सेव करें';
  @override
  String get propertySubmitForReview => 'समीक्षा के लिए भेजें';
  @override
  String get propertySavedDraft => 'ड्राफ़्ट सेव हो गया।';
  @override
  String get propertySubmittedForReview =>
      'लिस्टिंग समीक्षा के लिए भेज दी गई। स्वीकृति के बाद यह दिखेगी।';
  @override
  String get propertyDeleted => 'लिस्टिंग हटा दी गई।';
  @override
  String get propertyDeleteConfirmTitle => 'लिस्टिंग हटाएं?';
  @override
  String get propertyDeleteConfirmBody =>
      'इससे लिस्टिंग और अपलोड की गई फ़ोटो स्थायी रूप से हट जाएंगी।';
  @override
  String get propertySubmitConfirmTitle => 'समीक्षा के लिए भेजें?';
  @override
  String get propertySubmitConfirmBody =>
      'लिस्टिंग लाइव होने से पहले एडमिन द्वारा समीक्षा की जाएगी।';
  @override
  String get propertyUnderReviewNotice =>
      'यह लिस्टिंग समीक्षा में है और अभी संपादित नहीं की जा सकती।';
  @override
  String get propertyImageRequired =>
      'समीक्षा के लिए भेजने से पहले कम से कम एक फ़ोटो जोड़ें।';
  @override
  String get propertyAddressLineLabel => 'पता पंक्ति (वैकल्पिक)';
  @override
  String get propertyLandmarkLabel => 'लैंडमार्क (वैकल्पिक)';
  @override
  String get propertyLocalityHint => 'जैसे: मालवीय नगर';
  @override
  String get propertyCityHint => 'जैसे: जयपुर';
  @override
  String get propertyStateHint => 'जैसे: राजस्थान';
  @override
  String get propertyRentHint => 'रुपये में मासिक किराया';
  @override
  String get propertyDepositHint => 'रुपये में सुरक्षा जमा (वैकल्पिक)';
  @override
  String get propertyLatitudeLabel => 'अक्षांश (वैकल्पिक)';
  @override
  String get propertyLongitudeLabel => 'देशांतर (वैकल्पिक)';
  @override
  String get propertyTitleInvalid =>
      'शीर्षक 5 से 120 अक्षरों के बीच होना चाहिए।';
  @override
  String get propertyDescriptionInvalid =>
      'विवरण 20 से 4000 अक्षरों के बीच होना चाहिए।';
  @override
  String get propertyRentInvalid =>
      '100 से 1,00,00,000 के बीच मान्य मासिक किराया दर्ज करें।';
  @override
  String get propertyDepositInvalid => 'मान्य जमा राशि दर्ज करें।';
  @override
  String get propertyCoordinatesInvalid =>
      'अक्षांश और देशांतर दोनों भरें, या दोनों खाली छोड़ें।';
  @override
  String get propertyImagesInvalid => 'फ़ोटो की संख्या जांचें।';
  @override
  String get propertyTextInvalid => 'इस फ़ील्ड की लंबाई जांचें।';
  @override
  String get propertyStatusDraft => 'ड्राफ़्ट';
  @override
  String get propertyStatusPending => 'समीक्षा में';
  @override
  String get propertyStatusApproved => 'लाइव';
  @override
  String get propertyStatusRejected => 'अस्वीकृत';
  @override
  String get propertyStatusArchived => 'संग्रहीत';
  @override
  String get propertyStatusRented => 'किराए पर';
  @override
  String get propertyEditAction => 'संपादित करें';
  @override
  String get propertySubmitAction => 'समीक्षा के लिए भेजें';
  @override
  String get propertyRejectionReasonLabel => 'कारण';

  // Phase 2: owner verification --------------------------------------------
  @override
  String get ownerVerificationSubtitle =>
      'सत्यापित ओनर बैज पाने के लिए पहचान दस्तावेज़ जमा करें।';
  @override
  String get ownerVerificationStatusLabel => 'सत्यापन स्थिति';
  @override
  String get ownerVerificationStatusNotSubmitted => 'जमा नहीं किया';
  @override
  String get ownerVerificationStatusPending => 'समीक्षा में';
  @override
  String get ownerVerificationStatusApproved => 'स्वीकृत';
  @override
  String get ownerVerificationStatusRejected => 'अस्वीकृत';
  @override
  String get ownerVerificationDocsLabel => 'दस्तावेज़';
  @override
  String get ownerVerificationDocsHint =>
      'पहचान पत्र की 1–5 साफ़ फ़ोटो या PDF अपलोड करें (हर एक अधिकतम 10 MB)।';
  @override
  String get ownerVerificationSubmit => 'सत्यापन जमा करें';
  @override
  String get ownerVerificationSubmitted =>
      'सत्यापन दस्तावेज़ समीक्षा के लिए जमा हो गए।';
  @override
  String get ownerVerificationNotesLabel => 'समीक्षक टिप्पणी';
  @override
  String get ownerVerificationResubmitHint =>
      'आप नए दस्तावेज़ अपलोड करके दोबारा जमा कर सकते हैं।';
  @override
  String get ownerVerificationPendingNotice =>
      'आपके दस्तावेज़ समीक्षा में हैं। निर्णय होने पर हम आपको सूचित करेंगे।';
  @override
  String get ownerVerificationApprovedNotice =>
      'आपका ओनर सत्यापन स्वीकृत है। आपकी लिस्टिंग पर सत्यापित बैज दिखता है।';
  @override
  String get ownerVerificationRejectedNotice =>
      'आपका सत्यापन अस्वीकृत हुआ। टिप्पणी देखें और नए दस्तावेज़ जमा करें।';
  @override
  String get ownerVerificationDocumentLabel => 'सत्यापन दस्तावेज़';
  @override
  String get ownerVerificationNoDocuments =>
      'अभी कोई दस्तावेज़ अपलोड नहीं हुआ।';
  @override
  String get ownerVerificationUploadDocuments => 'दस्तावेज़ अपलोड करें';

  // Phase 2: admin moderation -----------------------------------------------
  @override
  String get adminModerationNotice =>
      'मॉडरेशन कार्रवाइयां विश्वसनीय SQL RPCs से चलती हैं, दर सीमित हैं और ऑडिट लॉग में दर्ज होती हैं।';
  @override
  String get adminApprove => 'स्वीकृत करें';
  @override
  String get adminReject => 'अस्वीकार करें';
  @override
  String get adminRejectTitle => 'कारण के साथ अस्वीकार करें';
  @override
  String get adminRejectReasonLabel => 'कारण';
  @override
  String get adminRejectReasonHint =>
      'बताएं कि क्या बदलना है (ओनर को दिखाया जाएगा)।';
  @override
  String get adminRejectReasonRequired =>
      'कम से कम 3 अक्षरों का कारण दर्ज करें।';
  @override
  String get adminPropertyApproved => 'लिस्टिंग स्वीकृत और प्रकाशित हो गई।';
  @override
  String get adminPropertyRejected => 'लिस्टिंग अस्वीकृत कर दी गई।';
  @override
  String get adminVerificationApproved => 'ओनर सत्यापन स्वीकृत हुआ।';
  @override
  String get adminVerificationRejected => 'ओनर सत्यापन अस्वीकृत हुआ।';
  @override
  String get adminVerificationDocumentsTitle => 'जमा किए गए दस्तावेज़';
  @override
  String get adminVerificationNoDocuments => 'कोई दस्तावेज़ नहीं मिला।';
  @override
  String get adminViewDocument => 'देखें';
  @override
  String get adminDocumentOpenFailed => 'दस्तावेज़ नहीं खोला जा सका।';
  @override
  String get adminVerificationSubmittedAt => 'जमा किया गया';
  @override
  String get adminBroadcastSubtitle =>
      'सक्रिय उपयोगकर्ताओं को इन-ऐप सूचना और पुश संदेश भेजें।';
  @override
  String get adminBroadcastTitleLabel => 'सूचना शीर्षक';
  @override
  String get adminBroadcastTitleHint => 'छोटा शीर्षक (3–100 अक्षर)';
  @override
  String get adminBroadcastBodyLabel => 'संदेश';
  @override
  String get adminBroadcastBodyHint => 'संदेश (3–500 अक्षर)';
  @override
  String get adminBroadcastSend => 'सूचना भेजें';
  @override
  String get adminBroadcastConfirmTitle => 'सभी सक्रिय उपयोगकर्ताओं को भेजें?';
  @override
  String get adminBroadcastConfirmBody =>
      'हर सक्रिय खाते को यह सूचना मिलेगी। इसे वापस नहीं लिया जा सकता।';
  @override
  String adminBroadcastSent(int recipients, int delivered) =>
      '$recipients उपयोगकर्ताओं को भेजा गया ($delivered पुश डिलीवर हुए)।';
  @override
  String get adminActionFailedNotice => 'कार्रवाई पूरी नहीं हो सकी।';

  // Phase 2: account deletion ------------------------------------------------
  @override
  String get settingsDeleteAccount => 'खाता हटाएं';
  @override
  String get settingsDeleteAccountDescription =>
      'अपना खाता, लिस्टिंग और अपलोड की गई फ़ाइलें स्थायी रूप से हटाएं।';
  @override
  String get settingsDeleteAccountConfirmTitle => 'अपना खाता हटाएं?';
  @override
  String get settingsDeleteAccountConfirmBody =>
      'इससे आपकी प्रोफ़ाइल, लिस्टिंग, फ़ोटो और सत्यापन दस्तावेज़ स्थायी रूप से हट जाएंगे। इसे वापस नहीं लिया जा सकता।';
  @override
  String get settingsDeleteAccountConfirmLabel => 'स्थायी रूप से हटाएं';
}
