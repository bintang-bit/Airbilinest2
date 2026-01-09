import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_id.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('id')
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'AirBilinest'**
  String get appName;

  /// No description provided for @appTagline.
  ///
  /// In en, this message translates to:
  /// **'Neonatal Care Made Smarter'**
  String get appTagline;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login;

  /// No description provided for @loginWithBiometrics.
  ///
  /// In en, this message translates to:
  /// **'Login with Biometrics'**
  String get loginWithBiometrics;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @enterYourEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter your email'**
  String get enterYourEmail;

  /// No description provided for @enterYourPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get enterYourPassword;

  /// No description provided for @rememberMe.
  ///
  /// In en, this message translates to:
  /// **'Remember me'**
  String get rememberMe;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password?'**
  String get forgotPassword;

  /// No description provided for @or.
  ///
  /// In en, this message translates to:
  /// **'OR'**
  String get or;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @patients.
  ///
  /// In en, this message translates to:
  /// **'Patients'**
  String get patients;

  /// No description provided for @devices.
  ///
  /// In en, this message translates to:
  /// **'Devices'**
  String get devices;

  /// No description provided for @chat.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get chat;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @dashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get dashboard;

  /// No description provided for @quickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick Actions'**
  String get quickActions;

  /// No description provided for @newBilinorm.
  ///
  /// In en, this message translates to:
  /// **'New BiliNorm'**
  String get newBilinorm;

  /// No description provided for @addPatient.
  ///
  /// In en, this message translates to:
  /// **'Add Patient'**
  String get addPatient;

  /// No description provided for @monitorDevices.
  ///
  /// In en, this message translates to:
  /// **'Monitor Devices'**
  String get monitorDevices;

  /// No description provided for @consultations.
  ///
  /// In en, this message translates to:
  /// **'Consultations'**
  String get consultations;

  /// No description provided for @todaysSummary.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Summary'**
  String get todaysSummary;

  /// No description provided for @activePatients.
  ///
  /// In en, this message translates to:
  /// **'Active Patients'**
  String get activePatients;

  /// No description provided for @underPhototherapy.
  ///
  /// In en, this message translates to:
  /// **'Under Phototherapy'**
  String get underPhototherapy;

  /// No description provided for @highTsbAlerts.
  ///
  /// In en, this message translates to:
  /// **'High TSB Alerts'**
  String get highTsbAlerts;

  /// No description provided for @devicesOnline.
  ///
  /// In en, this message translates to:
  /// **'Devices Online'**
  String get devicesOnline;

  /// No description provided for @recentPatients.
  ///
  /// In en, this message translates to:
  /// **'Recent Patients'**
  String get recentPatients;

  /// No description provided for @viewAll.
  ///
  /// In en, this message translates to:
  /// **'View All'**
  String get viewAll;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @highTsbAlert.
  ///
  /// In en, this message translates to:
  /// **'High TSB Alert'**
  String get highTsbAlert;

  /// No description provided for @phototherapyComplete.
  ///
  /// In en, this message translates to:
  /// **'Phototherapy Complete'**
  String get phototherapyComplete;

  /// No description provided for @deviceConnected.
  ///
  /// In en, this message translates to:
  /// **'Device Connected'**
  String get deviceConnected;

  /// No description provided for @tsbUpdated.
  ///
  /// In en, this message translates to:
  /// **'TSB Updated'**
  String get tsbUpdated;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get editProfile;

  /// No description provided for @accountDetails.
  ///
  /// In en, this message translates to:
  /// **'Account Details'**
  String get accountDetails;

  /// No description provided for @phone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phone;

  /// No description provided for @role.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get role;

  /// No description provided for @hospital.
  ///
  /// In en, this message translates to:
  /// **'Hospital'**
  String get hospital;

  /// No description provided for @ward.
  ///
  /// In en, this message translates to:
  /// **'Ward'**
  String get ward;

  /// No description provided for @preferences.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get preferences;

  /// No description provided for @units.
  ///
  /// In en, this message translates to:
  /// **'Units'**
  String get units;

  /// No description provided for @security.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get security;

  /// No description provided for @biometricLogin.
  ///
  /// In en, this message translates to:
  /// **'Biometric Login'**
  String get biometricLogin;

  /// No description provided for @changePassword.
  ///
  /// In en, this message translates to:
  /// **'Change Password'**
  String get changePassword;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @helpAndSupport.
  ///
  /// In en, this message translates to:
  /// **'Help & Support'**
  String get helpAndSupport;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// No description provided for @logoutConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logoutConfirmTitle;

  /// No description provided for @logoutConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to logout?'**
  String get logoutConfirmMessage;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @selectLanguage.
  ///
  /// In en, this message translates to:
  /// **'Select Language'**
  String get selectLanguage;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @indonesian.
  ///
  /// In en, this message translates to:
  /// **'Bahasa Indonesia'**
  String get indonesian;

  /// No description provided for @languageChanged.
  ///
  /// In en, this message translates to:
  /// **'Language changed'**
  String get languageChanged;

  /// No description provided for @patientDetails.
  ///
  /// In en, this message translates to:
  /// **'Patient Details'**
  String get patientDetails;

  /// No description provided for @clinicalInformation.
  ///
  /// In en, this message translates to:
  /// **'Clinical Information'**
  String get clinicalInformation;

  /// No description provided for @dateOfBirth.
  ///
  /// In en, this message translates to:
  /// **'Date of Birth'**
  String get dateOfBirth;

  /// No description provided for @postnatalAge.
  ///
  /// In en, this message translates to:
  /// **'Postnatal Age'**
  String get postnatalAge;

  /// No description provided for @gestationalAge.
  ///
  /// In en, this message translates to:
  /// **'Gestational Age'**
  String get gestationalAge;

  /// No description provided for @birthWeight.
  ///
  /// In en, this message translates to:
  /// **'Birth Weight'**
  String get birthWeight;

  /// No description provided for @riskFactors.
  ///
  /// In en, this message translates to:
  /// **'Risk Factors'**
  String get riskFactors;

  /// No description provided for @latestTsb.
  ///
  /// In en, this message translates to:
  /// **'Latest TSB'**
  String get latestTsb;

  /// No description provided for @noTsbReadings.
  ///
  /// In en, this message translates to:
  /// **'No TSB readings yet'**
  String get noTsbReadings;

  /// No description provided for @withinSafeRange.
  ///
  /// In en, this message translates to:
  /// **'Within Safe Range'**
  String get withinSafeRange;

  /// No description provided for @observeClosely.
  ///
  /// In en, this message translates to:
  /// **'Observe Closely'**
  String get observeClosely;

  /// No description provided for @considerPhototherapy.
  ///
  /// In en, this message translates to:
  /// **'Consider Phototherapy'**
  String get considerPhototherapy;

  /// No description provided for @treatmentRequired.
  ///
  /// In en, this message translates to:
  /// **'Treatment Required'**
  String get treatmentRequired;

  /// No description provided for @activePhototherapy.
  ///
  /// In en, this message translates to:
  /// **'Active Phototherapy'**
  String get activePhototherapy;

  /// No description provided for @sessionInProgress.
  ///
  /// In en, this message translates to:
  /// **'Session in progress'**
  String get sessionInProgress;

  /// No description provided for @newBilinormCalculation.
  ///
  /// In en, this message translates to:
  /// **'NEW BILINORM CALCULATION'**
  String get newBilinormCalculation;

  /// No description provided for @viewTsbHistory.
  ///
  /// In en, this message translates to:
  /// **'VIEW TSB HISTORY'**
  String get viewTsbHistory;

  /// No description provided for @bilinormResult.
  ///
  /// In en, this message translates to:
  /// **'BiliNorm Result'**
  String get bilinormResult;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @saveToEmr.
  ///
  /// In en, this message translates to:
  /// **'SAVE TO EMR'**
  String get saveToEmr;

  /// No description provided for @startPhototherapy.
  ///
  /// In en, this message translates to:
  /// **'START PHOTOTHERAPY'**
  String get startPhototherapy;

  /// No description provided for @treatmentThresholds.
  ///
  /// In en, this message translates to:
  /// **'Treatment Thresholds'**
  String get treatmentThresholds;

  /// No description provided for @ptThreshold.
  ///
  /// In en, this message translates to:
  /// **'PT Threshold'**
  String get ptThreshold;

  /// No description provided for @exchangeThreshold.
  ///
  /// In en, this message translates to:
  /// **'Exchange Threshold'**
  String get exchangeThreshold;

  /// No description provided for @above.
  ///
  /// In en, this message translates to:
  /// **'above'**
  String get above;

  /// No description provided for @below.
  ///
  /// In en, this message translates to:
  /// **'below'**
  String get below;

  /// No description provided for @riskAssessment.
  ///
  /// In en, this message translates to:
  /// **'Risk Assessment'**
  String get riskAssessment;

  /// No description provided for @abeRisk.
  ///
  /// In en, this message translates to:
  /// **'ABE Risk'**
  String get abeRisk;

  /// No description provided for @ksdRisk.
  ///
  /// In en, this message translates to:
  /// **'KSD Risk'**
  String get ksdRisk;

  /// No description provided for @bindmAssessment.
  ///
  /// In en, this message translates to:
  /// **'BIND-M Assessment'**
  String get bindmAssessment;

  /// No description provided for @score.
  ///
  /// In en, this message translates to:
  /// **'Score'**
  String get score;

  /// No description provided for @recommendedActions.
  ///
  /// In en, this message translates to:
  /// **'Recommended Actions'**
  String get recommendedActions;

  /// No description provided for @bilirubinNomogram.
  ///
  /// In en, this message translates to:
  /// **'Bilirubin Nomogram'**
  String get bilirubinNomogram;

  /// No description provided for @noTreatment.
  ///
  /// In en, this message translates to:
  /// **'No Treatment Needed'**
  String get noTreatment;

  /// No description provided for @observe.
  ///
  /// In en, this message translates to:
  /// **'Observe'**
  String get observe;

  /// No description provided for @startPt.
  ///
  /// In en, this message translates to:
  /// **'Start Phototherapy'**
  String get startPt;

  /// No description provided for @intensivePt.
  ///
  /// In en, this message translates to:
  /// **'Intensive Phototherapy'**
  String get intensivePt;

  /// No description provided for @considerExchange.
  ///
  /// In en, this message translates to:
  /// **'Consider Exchange Transfusion'**
  String get considerExchange;

  /// No description provided for @saveToEmrTitle.
  ///
  /// In en, this message translates to:
  /// **'Save to EMR'**
  String get saveToEmrTitle;

  /// No description provided for @saveToEmrMessage.
  ///
  /// In en, this message translates to:
  /// **'This result will be saved to the patient\'s Electronic Medical Record.'**
  String get saveToEmrMessage;

  /// No description provided for @tsbLevel.
  ///
  /// In en, this message translates to:
  /// **'TSB Level'**
  String get tsbLevel;

  /// No description provided for @recommendation.
  ///
  /// In en, this message translates to:
  /// **'Recommendation'**
  String get recommendation;

  /// No description provided for @timestamp.
  ///
  /// In en, this message translates to:
  /// **'Timestamp'**
  String get timestamp;

  /// No description provided for @resultSavedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Result saved to EMR successfully'**
  String get resultSavedSuccess;

  /// No description provided for @deviceMonitor.
  ///
  /// In en, this message translates to:
  /// **'Device Monitor'**
  String get deviceMonitor;

  /// No description provided for @deviceStatus.
  ///
  /// In en, this message translates to:
  /// **'Device Status'**
  String get deviceStatus;

  /// No description provided for @online.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get online;

  /// No description provided for @offline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get offline;

  /// No description provided for @irradiance.
  ///
  /// In en, this message translates to:
  /// **'Irradiance'**
  String get irradiance;

  /// No description provided for @intensity.
  ///
  /// In en, this message translates to:
  /// **'Intensity'**
  String get intensity;

  /// No description provided for @temperature.
  ///
  /// In en, this message translates to:
  /// **'Temperature'**
  String get temperature;

  /// No description provided for @sessionDuration.
  ///
  /// In en, this message translates to:
  /// **'Session Duration'**
  String get sessionDuration;

  /// No description provided for @faq.
  ///
  /// In en, this message translates to:
  /// **'FAQ'**
  String get faq;

  /// No description provided for @contactUs.
  ///
  /// In en, this message translates to:
  /// **'Contact Us'**
  String get contactUs;

  /// No description provided for @resources.
  ///
  /// In en, this message translates to:
  /// **'Resources'**
  String get resources;

  /// No description provided for @userGuide.
  ///
  /// In en, this message translates to:
  /// **'User Guide'**
  String get userGuide;

  /// No description provided for @videoTutorials.
  ///
  /// In en, this message translates to:
  /// **'Video Tutorials'**
  String get videoTutorials;

  /// No description provided for @clinicalGuidelines.
  ///
  /// In en, this message translates to:
  /// **'Clinical Guidelines'**
  String get clinicalGuidelines;

  /// No description provided for @version.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get version;

  /// No description provided for @termsOfService.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get termsOfService;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// No description provided for @openSourceLicenses.
  ///
  /// In en, this message translates to:
  /// **'Open Source Licenses'**
  String get openSourceLicenses;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get comingSoon;

  /// No description provided for @editPatientComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Edit patient coming soon'**
  String get editPatientComingSoon;

  /// No description provided for @tsbHistoryComingSoon.
  ///
  /// In en, this message translates to:
  /// **'TSB history coming soon'**
  String get tsbHistoryComingSoon;

  /// No description provided for @addPatientFormComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Add patient form coming soon'**
  String get addPatientFormComingSoon;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'id'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'id':
      return AppLocalizationsId();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
