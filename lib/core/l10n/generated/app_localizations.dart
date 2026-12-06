import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ur.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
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

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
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
    Locale('ur'),
  ];

  /// The title of the application
  ///
  /// In en, this message translates to:
  /// **'HealthDastaan'**
  String get appTitle;

  /// Home bottom navigation tab
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get tabHome;

  /// Book of Life bottom navigation tab
  ///
  /// In en, this message translates to:
  /// **'Book of Life'**
  String get tabBookOfLife;

  /// Mental Health bottom navigation tab
  ///
  /// In en, this message translates to:
  /// **'Mental Health'**
  String get tabMentalHealth;

  /// Doctors bottom navigation tab
  ///
  /// In en, this message translates to:
  /// **'Doctors'**
  String get tabDoctors;

  /// Profile bottom navigation tab
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get tabProfile;

  /// Title for the system status screen
  ///
  /// In en, this message translates to:
  /// **'System Status'**
  String get systemStatusTitle;

  /// Subtitle for system status screen
  ///
  /// In en, this message translates to:
  /// **'End-to-end API & Service Connectivity'**
  String get systemStatusSubtitle;

  /// Label for backend REST API status
  ///
  /// In en, this message translates to:
  /// **'Backend REST API'**
  String get backendService;

  /// Label for database status
  ///
  /// In en, this message translates to:
  /// **'PostgreSQL Database'**
  String get databaseService;

  /// Label for AI service status
  ///
  /// In en, this message translates to:
  /// **'AI Health Service'**
  String get aiService;

  /// Status text when service is running
  ///
  /// In en, this message translates to:
  /// **'Operational'**
  String get statusOperational;

  /// Status text when service is degraded
  ///
  /// In en, this message translates to:
  /// **'Degraded'**
  String get statusDegraded;

  /// Status text when service is down
  ///
  /// In en, this message translates to:
  /// **'Offline / Down'**
  String get statusDown;

  /// Status text when service state is unknown
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get statusUnknown;

  /// Button to refresh health status
  ///
  /// In en, this message translates to:
  /// **'Refresh Status'**
  String get refreshStatus;

  /// Message shown while checking health
  ///
  /// In en, this message translates to:
  /// **'Checking service connectivity...'**
  String get checkingStatus;

  /// Message shown when offline
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Operating in offline mode.'**
  String get offlineBannerMessage;

  /// Language selector label
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageLabel;

  /// English language name
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// Urdu language name
  ///
  /// In en, this message translates to:
  /// **'اردو'**
  String get urdu;

  /// Roman Urdu language name
  ///
  /// In en, this message translates to:
  /// **'Roman Urdu'**
  String get romanUrdu;

  /// Label showing the current flavor environment
  ///
  /// In en, this message translates to:
  /// **'Environment'**
  String get environmentLabel;

  /// Label showing the active API base URL
  ///
  /// In en, this message translates to:
  /// **'API Base URL'**
  String get apiBaseUrlLabel;

  /// Placeholder content for unbuilt features
  ///
  /// In en, this message translates to:
  /// **'This feature module is under active construction.'**
  String get placeholderScreenContent;

  /// Retry button label
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// Generic unexpected error message
  ///
  /// In en, this message translates to:
  /// **'An unexpected error occurred. Please try again.'**
  String get unexpectedError;

  /// No description provided for @phrTitle.
  ///
  /// In en, this message translates to:
  /// **'Personal Health Record'**
  String get phrTitle;

  /// No description provided for @vitalsTitle.
  ///
  /// In en, this message translates to:
  /// **'Vitals & Biometrics'**
  String get vitalsTitle;

  /// No description provided for @addVital.
  ///
  /// In en, this message translates to:
  /// **'Log Vital Sign'**
  String get addVital;

  /// No description provided for @conditionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Conditions & Diagnoses'**
  String get conditionsTitle;

  /// No description provided for @addCondition.
  ///
  /// In en, this message translates to:
  /// **'Add Condition'**
  String get addCondition;

  /// No description provided for @medicationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Prescriptions & Medications'**
  String get medicationsTitle;

  /// No description provided for @addMedication.
  ///
  /// In en, this message translates to:
  /// **'Add Medication'**
  String get addMedication;

  /// No description provided for @allergiesTitle.
  ///
  /// In en, this message translates to:
  /// **'Allergies & Intolerances'**
  String get allergiesTitle;

  /// No description provided for @addAllergy.
  ///
  /// In en, this message translates to:
  /// **'Add Allergy'**
  String get addAllergy;

  /// No description provided for @documentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Medical Documents & Reports'**
  String get documentsTitle;

  /// No description provided for @uploadDocument.
  ///
  /// In en, this message translates to:
  /// **'Upload Document'**
  String get uploadDocument;

  /// No description provided for @patientProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Patient Demographics Profile'**
  String get patientProfileTitle;

  /// No description provided for @noRecordsFound.
  ///
  /// In en, this message translates to:
  /// **'No records found in this category.'**
  String get noRecordsFound;

  /// No description provided for @fhirReadOnlyNotice.
  ///
  /// In en, this message translates to:
  /// **'Read-only view. This bundle contains private health information.'**
  String get fhirReadOnlyNotice;

  /// No description provided for @errorFallback.
  ///
  /// In en, this message translates to:
  /// **'We could not complete this request.'**
  String get errorFallback;

  /// No description provided for @errorBadRequest.
  ///
  /// In en, this message translates to:
  /// **'Check your entries and try again.'**
  String get errorBadRequest;

  /// No description provided for @errorUnauthorized.
  ///
  /// In en, this message translates to:
  /// **'We could not verify your sign-in. Try again.'**
  String get errorUnauthorized;

  /// No description provided for @errorForbidden.
  ///
  /// In en, this message translates to:
  /// **'You do not have access to this action.'**
  String get errorForbidden;

  /// No description provided for @errorNotFound.
  ///
  /// In en, this message translates to:
  /// **'This item is unavailable.'**
  String get errorNotFound;

  /// No description provided for @errorMethodNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'This action is unavailable.'**
  String get errorMethodNotAllowed;

  /// No description provided for @errorConflict.
  ///
  /// In en, this message translates to:
  /// **'We could not complete this request. Review the details and try again.'**
  String get errorConflict;

  /// No description provided for @errorUnprocessableEntity.
  ///
  /// In en, this message translates to:
  /// **'Check your entries and try again.'**
  String get errorUnprocessableEntity;

  /// No description provided for @errorTooManyRequests.
  ///
  /// In en, this message translates to:
  /// **'Wait a moment before trying again.'**
  String get errorTooManyRequests;

  /// No description provided for @errorInternalServerError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again in a moment.'**
  String get errorInternalServerError;

  /// No description provided for @errorNotImplemented.
  ///
  /// In en, this message translates to:
  /// **'This action is unavailable.'**
  String get errorNotImplemented;

  /// No description provided for @errorBadGateway.
  ///
  /// In en, this message translates to:
  /// **'The service is temporarily unavailable. Try again shortly.'**
  String get errorBadGateway;

  /// No description provided for @errorServiceUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The service is temporarily unavailable. Try again shortly.'**
  String get errorServiceUnavailable;

  /// No description provided for @errorDatabaseError.
  ///
  /// In en, this message translates to:
  /// **'We could not complete this request. Try again later.'**
  String get errorDatabaseError;

  /// No description provided for @errorPayloadTooLarge.
  ///
  /// In en, this message translates to:
  /// **'Choose a smaller file and try again.'**
  String get errorPayloadTooLarge;

  /// No description provided for @errorPractitionerNotApproved.
  ///
  /// In en, this message translates to:
  /// **'Your doctor access is unavailable. Check your application status.'**
  String get errorPractitionerNotApproved;

  /// No description provided for @errorRejectionReasonRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a reason for rejecting this application.'**
  String get errorRejectionReasonRequired;

  /// No description provided for @errorUserNotVerified.
  ///
  /// In en, this message translates to:
  /// **'The applicant must verify their account before you can approve it.'**
  String get errorUserNotVerified;

  /// No description provided for @errorInvalidStatusTransition.
  ///
  /// In en, this message translates to:
  /// **'This action is not valid for the current status.'**
  String get errorInvalidStatusTransition;

  /// No description provided for @errorDecisionAlreadyRecorded.
  ///
  /// In en, this message translates to:
  /// **'A decision has already been recorded. Refresh to see it.'**
  String get errorDecisionAlreadyRecorded;

  /// No description provided for @errorRegistrationConflict.
  ///
  /// In en, this message translates to:
  /// **'We could not complete registration with these details.'**
  String get errorRegistrationConflict;

  /// No description provided for @errorDuplicateRegistrationNumber.
  ///
  /// In en, this message translates to:
  /// **'Check your registration number and try again.'**
  String get errorDuplicateRegistrationNumber;

  /// No description provided for @errorAccountExists.
  ///
  /// In en, this message translates to:
  /// **'We could not complete registration with these details.'**
  String get errorAccountExists;

  /// No description provided for @errorPendingVerification.
  ///
  /// In en, this message translates to:
  /// **'Verify your contact details to continue.'**
  String get errorPendingVerification;

  /// No description provided for @errorPractitionerRejected.
  ///
  /// In en, this message translates to:
  /// **'Your doctor application was rejected. View the decision for details.'**
  String get errorPractitionerRejected;

  /// No description provided for @errorOrganizationPending.
  ///
  /// In en, this message translates to:
  /// **'Your clinic or hospital is awaiting approval.'**
  String get errorOrganizationPending;

  /// No description provided for @errorAccountSuspended.
  ///
  /// In en, this message translates to:
  /// **'Your account is suspended. Contact support for help.'**
  String get errorAccountSuspended;

  /// No description provided for @errorAccountLocked.
  ///
  /// In en, this message translates to:
  /// **'Your account is locked. Contact support for help.'**
  String get errorAccountLocked;

  /// No description provided for @errorMfaRequired.
  ///
  /// In en, this message translates to:
  /// **'Complete the security check to continue.'**
  String get errorMfaRequired;

  /// No description provided for @errorMfaInvalid.
  ///
  /// In en, this message translates to:
  /// **'We could not verify this code. Try again.'**
  String get errorMfaInvalid;

  /// No description provided for @errorInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Check your sign-in details and try again.'**
  String get errorInvalidCredentials;

  /// No description provided for @errorOtpInvalid.
  ///
  /// In en, this message translates to:
  /// **'Check the verification code and try again.'**
  String get errorOtpInvalid;

  /// No description provided for @errorOtpExpired.
  ///
  /// In en, this message translates to:
  /// **'This code has expired. Request a new code.'**
  String get errorOtpExpired;

  /// No description provided for @errorRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Wait before trying again.'**
  String get errorRateLimited;

  /// No description provided for @errorWrongPortal.
  ///
  /// In en, this message translates to:
  /// **'Use the portal for your account to sign in.'**
  String get errorWrongPortal;

  /// No description provided for @applicationStatus.
  ///
  /// In en, this message translates to:
  /// **'Application status'**
  String get applicationStatus;

  /// No description provided for @signInAgain.
  ///
  /// In en, this message translates to:
  /// **'Back to sign in'**
  String get signInAgain;

  /// No description provided for @reviewReady.
  ///
  /// In en, this message translates to:
  /// **'Credentials submitted for review.'**
  String get reviewReady;

  /// No description provided for @reviewIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Add the missing credentials.'**
  String get reviewIncomplete;

  /// No description provided for @pmdcCredential.
  ///
  /// In en, this message translates to:
  /// **'PMDC certificate'**
  String get pmdcCredential;

  /// No description provided for @degreeCredential.
  ///
  /// In en, this message translates to:
  /// **'Degree'**
  String get degreeCredential;

  /// No description provided for @cnicCredential.
  ///
  /// In en, this message translates to:
  /// **'CNIC copy'**
  String get cnicCredential;

  /// No description provided for @chooseClinicalFile.
  ///
  /// In en, this message translates to:
  /// **'Choose file'**
  String get chooseClinicalFile;

  /// No description provided for @clinicalFileRules.
  ///
  /// In en, this message translates to:
  /// **'PDF, JPEG, or PNG, up to 5 MiB.'**
  String get clinicalFileRules;

  /// No description provided for @invalidClinicalFile.
  ///
  /// In en, this message translates to:
  /// **'Select a valid PDF, JPEG, or PNG file up to 5 MiB.'**
  String get invalidClinicalFile;

  /// No description provided for @replaceCredential.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get replaceCredential;

  /// No description provided for @deleteCredential.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteCredential;

  /// No description provided for @deleteCredentialTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this credential?'**
  String get deleteCredentialTitle;

  /// No description provided for @deleteCredentialNotice.
  ///
  /// In en, this message translates to:
  /// **'You can submit another copy while the application is pending.'**
  String get deleteCredentialNotice;

  /// No description provided for @resubmitApplication.
  ///
  /// In en, this message translates to:
  /// **'Resubmit application'**
  String get resubmitApplication;

  /// No description provided for @confirmReason.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get confirmReason;

  /// No description provided for @unknownStatus.
  ///
  /// In en, this message translates to:
  /// **'Unknown status'**
  String get unknownStatus;

  /// No description provided for @otpLabel.
  ///
  /// In en, this message translates to:
  /// **'Verification code'**
  String get otpLabel;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @statusConsentStatusActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get statusConsentStatusActive;

  /// No description provided for @statusConsentStatusWithdrawn.
  ///
  /// In en, this message translates to:
  /// **'Withdrawn'**
  String get statusConsentStatusWithdrawn;

  /// No description provided for @statusConsentStatusExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get statusConsentStatusExpired;

  /// No description provided for @statusConsentAccessRead.
  ///
  /// In en, this message translates to:
  /// **'View only'**
  String get statusConsentAccessRead;

  /// No description provided for @statusConsentAccessWrite.
  ///
  /// In en, this message translates to:
  /// **'Edit access'**
  String get statusConsentAccessWrite;

  /// No description provided for @statusDoctorVerificationPending.
  ///
  /// In en, this message translates to:
  /// **'Awaiting approval'**
  String get statusDoctorVerificationPending;

  /// No description provided for @statusDoctorVerificationApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get statusDoctorVerificationApproved;

  /// No description provided for @statusDoctorVerificationRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get statusDoctorVerificationRejected;

  /// No description provided for @statusClinicHospitalStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Awaiting approval'**
  String get statusClinicHospitalStatusPending;

  /// No description provided for @statusClinicHospitalStatusVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get statusClinicHospitalStatusVerified;

  /// No description provided for @statusClinicHospitalStatusSuspended.
  ///
  /// In en, this message translates to:
  /// **'Suspended'**
  String get statusClinicHospitalStatusSuspended;

  /// No description provided for @statusClinicHospitalStatusRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get statusClinicHospitalStatusRejected;

  /// No description provided for @statusUserStatusPendingVerification.
  ///
  /// In en, this message translates to:
  /// **'Awaiting verification'**
  String get statusUserStatusPendingVerification;

  /// No description provided for @statusUserStatusActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get statusUserStatusActive;

  /// No description provided for @statusUserStatusSuspended.
  ///
  /// In en, this message translates to:
  /// **'Suspended'**
  String get statusUserStatusSuspended;

  /// No description provided for @statusUserStatusLocked.
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get statusUserStatusLocked;

  /// No description provided for @statusUserStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get statusUserStatusPending;

  /// No description provided for @statusUserStatusBlocked.
  ///
  /// In en, this message translates to:
  /// **'Blocked'**
  String get statusUserStatusBlocked;

  /// No description provided for @statusRecordVerificationUnconfirmed.
  ///
  /// In en, this message translates to:
  /// **'Unconfirmed'**
  String get statusRecordVerificationUnconfirmed;

  /// No description provided for @statusRecordVerificationProvisional.
  ///
  /// In en, this message translates to:
  /// **'Provisional'**
  String get statusRecordVerificationProvisional;

  /// No description provided for @statusRecordVerificationDifferential.
  ///
  /// In en, this message translates to:
  /// **'Possible diagnosis'**
  String get statusRecordVerificationDifferential;

  /// No description provided for @statusRecordVerificationConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get statusRecordVerificationConfirmed;

  /// No description provided for @statusRecordVerificationRefuted.
  ///
  /// In en, this message translates to:
  /// **'Ruled out'**
  String get statusRecordVerificationRefuted;

  /// No description provided for @statusRecordVerificationEnteredInError.
  ///
  /// In en, this message translates to:
  /// **'Entered in error'**
  String get statusRecordVerificationEnteredInError;

  /// No description provided for @statusAppointmentStatusProposed.
  ///
  /// In en, this message translates to:
  /// **'Proposed'**
  String get statusAppointmentStatusProposed;

  /// No description provided for @statusAppointmentStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get statusAppointmentStatusPending;

  /// No description provided for @statusAppointmentStatusBooked.
  ///
  /// In en, this message translates to:
  /// **'Booked'**
  String get statusAppointmentStatusBooked;

  /// No description provided for @statusAppointmentStatusArrived.
  ///
  /// In en, this message translates to:
  /// **'Arrived'**
  String get statusAppointmentStatusArrived;

  /// No description provided for @statusAppointmentStatusFulfilled.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get statusAppointmentStatusFulfilled;

  /// No description provided for @statusAppointmentStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get statusAppointmentStatusCancelled;

  /// No description provided for @statusAppointmentStatusNoshow.
  ///
  /// In en, this message translates to:
  /// **'Did not attend'**
  String get statusAppointmentStatusNoshow;

  /// No description provided for @statusAppointmentStatusEnteredInError.
  ///
  /// In en, this message translates to:
  /// **'Entered in error'**
  String get statusAppointmentStatusEnteredInError;

  /// No description provided for @statusSyncStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Waiting to sync'**
  String get statusSyncStatusPending;

  /// No description provided for @statusSyncStatusProcessing.
  ///
  /// In en, this message translates to:
  /// **'Syncing'**
  String get statusSyncStatusProcessing;

  /// No description provided for @statusSyncStatusSynced.
  ///
  /// In en, this message translates to:
  /// **'Synced'**
  String get statusSyncStatusSynced;

  /// No description provided for @statusSyncStatusFailed.
  ///
  /// In en, this message translates to:
  /// **'Sync failed'**
  String get statusSyncStatusFailed;

  /// No description provided for @otpPageTitle.
  ///
  /// In en, this message translates to:
  /// **'Account Verification'**
  String get otpPageTitle;

  /// No description provided for @otpPageHeading.
  ///
  /// In en, this message translates to:
  /// **'Enter 6-Digit Code'**
  String get otpPageHeading;

  /// No description provided for @otpVerify.
  ///
  /// In en, this message translates to:
  /// **'Verify & Activate Account'**
  String get otpVerify;

  /// No description provided for @otpIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Please enter all 6 digits of the verification code.'**
  String get otpIncomplete;

  /// No description provided for @otpBack.
  ///
  /// In en, this message translates to:
  /// **'Back to Login'**
  String get otpBack;

  /// No description provided for @otpResend.
  ///
  /// In en, this message translates to:
  /// **'Resend Code'**
  String get otpResend;

  /// No description provided for @otpResendCountdown.
  ///
  /// In en, this message translates to:
  /// **'Resend code in {seconds}s'**
  String otpResendCountdown(int seconds);

  /// No description provided for @wrongPortalMobile.
  ///
  /// In en, this message translates to:
  /// **'Use the organization portal at healthdastaan.com or the admin portal at admin.healthdastaan.com, as appropriate for your account.'**
  String get wrongPortalMobile;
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
      <String>['en', 'ur'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ur':
      return AppLocalizationsUr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
