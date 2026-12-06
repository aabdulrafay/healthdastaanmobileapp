// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'HealthDastaan';

  @override
  String get tabHome => 'Home';

  @override
  String get tabBookOfLife => 'Book of Life';

  @override
  String get tabMentalHealth => 'Mental Health';

  @override
  String get tabDoctors => 'Doctors';

  @override
  String get tabProfile => 'Profile';

  @override
  String get systemStatusTitle => 'System Status';

  @override
  String get systemStatusSubtitle => 'End-to-end API & Service Connectivity';

  @override
  String get backendService => 'Backend REST API';

  @override
  String get databaseService => 'PostgreSQL Database';

  @override
  String get aiService => 'AI Health Service';

  @override
  String get statusOperational => 'Operational';

  @override
  String get statusDegraded => 'Degraded';

  @override
  String get statusDown => 'Offline / Down';

  @override
  String get statusUnknown => 'Unknown';

  @override
  String get refreshStatus => 'Refresh Status';

  @override
  String get checkingStatus => 'Checking service connectivity...';

  @override
  String get offlineBannerMessage =>
      'No internet connection. Operating in offline mode.';

  @override
  String get languageLabel => 'Language';

  @override
  String get english => 'English';

  @override
  String get urdu => 'اردو';

  @override
  String get romanUrdu => 'Roman Urdu';

  @override
  String get environmentLabel => 'Environment';

  @override
  String get apiBaseUrlLabel => 'API Base URL';

  @override
  String get placeholderScreenContent =>
      'This feature module is under active construction.';

  @override
  String get retry => 'Retry';

  @override
  String get unexpectedError =>
      'An unexpected error occurred. Please try again.';

  @override
  String get phrTitle => 'Personal Health Record';

  @override
  String get vitalsTitle => 'Vitals & Biometrics';

  @override
  String get addVital => 'Log Vital Sign';

  @override
  String get conditionsTitle => 'Conditions & Diagnoses';

  @override
  String get addCondition => 'Add Condition';

  @override
  String get medicationsTitle => 'Prescriptions & Medications';

  @override
  String get addMedication => 'Add Medication';

  @override
  String get allergiesTitle => 'Allergies & Intolerances';

  @override
  String get addAllergy => 'Add Allergy';

  @override
  String get documentsTitle => 'Medical Documents & Reports';

  @override
  String get uploadDocument => 'Upload Document';

  @override
  String get patientProfileTitle => 'Patient Demographics Profile';

  @override
  String get noRecordsFound => 'No records found in this category.';

  @override
  String get fhirReadOnlyNotice =>
      'Read-only view. This bundle contains private health information.';

  @override
  String get errorFallback => 'We could not complete this request.';

  @override
  String get errorBadRequest => 'Check your entries and try again.';

  @override
  String get errorUnauthorized =>
      'We could not verify your sign-in. Try again.';

  @override
  String get errorForbidden => 'You do not have access to this action.';

  @override
  String get errorNotFound => 'This item is unavailable.';

  @override
  String get errorMethodNotAllowed => 'This action is unavailable.';

  @override
  String get errorConflict =>
      'We could not complete this request. Review the details and try again.';

  @override
  String get errorUnprocessableEntity => 'Check your entries and try again.';

  @override
  String get errorTooManyRequests => 'Wait a moment before trying again.';

  @override
  String get errorInternalServerError =>
      'Something went wrong. Try again in a moment.';

  @override
  String get errorNotImplemented => 'This action is unavailable.';

  @override
  String get errorBadGateway =>
      'The service is temporarily unavailable. Try again shortly.';

  @override
  String get errorServiceUnavailable =>
      'The service is temporarily unavailable. Try again shortly.';

  @override
  String get errorDatabaseError =>
      'We could not complete this request. Try again later.';

  @override
  String get errorPayloadTooLarge => 'Choose a smaller file and try again.';

  @override
  String get errorPractitionerNotApproved =>
      'Your doctor access is unavailable. Check your application status.';

  @override
  String get errorRejectionReasonRequired =>
      'Enter a reason for rejecting this application.';

  @override
  String get errorUserNotVerified =>
      'The applicant must verify their account before you can approve it.';

  @override
  String get errorInvalidStatusTransition =>
      'This action is not valid for the current status.';

  @override
  String get errorDecisionAlreadyRecorded =>
      'A decision has already been recorded. Refresh to see it.';

  @override
  String get errorRegistrationConflict =>
      'We could not complete registration with these details.';

  @override
  String get errorDuplicateRegistrationNumber =>
      'Check your registration number and try again.';

  @override
  String get errorAccountExists =>
      'We could not complete registration with these details.';

  @override
  String get errorPendingVerification =>
      'Verify your contact details to continue.';

  @override
  String get errorPractitionerRejected =>
      'Your doctor application was rejected. View the decision for details.';

  @override
  String get errorOrganizationPending =>
      'Your clinic or hospital is awaiting approval.';

  @override
  String get errorAccountSuspended =>
      'Your account is suspended. Contact support for help.';

  @override
  String get errorAccountLocked =>
      'Your account is locked. Contact support for help.';

  @override
  String get errorMfaRequired => 'Complete the security check to continue.';

  @override
  String get errorMfaInvalid => 'We could not verify this code. Try again.';

  @override
  String get errorInvalidCredentials =>
      'Check your sign-in details and try again.';

  @override
  String get errorOtpInvalid => 'Check the verification code and try again.';

  @override
  String get errorOtpExpired => 'This code has expired. Request a new code.';

  @override
  String get errorRateLimited => 'Wait before trying again.';

  @override
  String get errorWrongPortal => 'Use the portal for your account to sign in.';

  @override
  String get applicationStatus => 'Application status';

  @override
  String get signInAgain => 'Back to sign in';

  @override
  String get reviewReady => 'Credentials submitted for review.';

  @override
  String get reviewIncomplete => 'Add the missing credentials.';

  @override
  String get pmdcCredential => 'PMDC certificate';

  @override
  String get degreeCredential => 'Degree';

  @override
  String get cnicCredential => 'CNIC copy';

  @override
  String get chooseClinicalFile => 'Choose file';

  @override
  String get clinicalFileRules => 'PDF, JPEG, or PNG, up to 5 MiB.';

  @override
  String get invalidClinicalFile =>
      'Select a valid PDF, JPEG, or PNG file up to 5 MiB.';

  @override
  String get replaceCredential => 'Replace';

  @override
  String get deleteCredential => 'Delete';

  @override
  String get deleteCredentialTitle => 'Delete this credential?';

  @override
  String get deleteCredentialNotice =>
      'You can submit another copy while the application is pending.';

  @override
  String get resubmitApplication => 'Resubmit application';

  @override
  String get confirmReason => 'Reason';

  @override
  String get unknownStatus => 'Unknown status';

  @override
  String get otpLabel => 'Verification code';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get statusConsentStatusActive => 'Active';

  @override
  String get statusConsentStatusWithdrawn => 'Withdrawn';

  @override
  String get statusConsentStatusExpired => 'Expired';

  @override
  String get statusConsentAccessRead => 'View only';

  @override
  String get statusConsentAccessWrite => 'Edit access';

  @override
  String get statusDoctorVerificationPending => 'Awaiting approval';

  @override
  String get statusDoctorVerificationApproved => 'Approved';

  @override
  String get statusDoctorVerificationRejected => 'Rejected';

  @override
  String get statusClinicHospitalStatusPending => 'Awaiting approval';

  @override
  String get statusClinicHospitalStatusVerified => 'Verified';

  @override
  String get statusClinicHospitalStatusSuspended => 'Suspended';

  @override
  String get statusClinicHospitalStatusRejected => 'Rejected';

  @override
  String get statusUserStatusPendingVerification => 'Awaiting verification';

  @override
  String get statusUserStatusActive => 'Active';

  @override
  String get statusUserStatusSuspended => 'Suspended';

  @override
  String get statusUserStatusLocked => 'Locked';

  @override
  String get statusUserStatusPending => 'Pending';

  @override
  String get statusUserStatusBlocked => 'Blocked';

  @override
  String get statusRecordVerificationUnconfirmed => 'Unconfirmed';

  @override
  String get statusRecordVerificationProvisional => 'Provisional';

  @override
  String get statusRecordVerificationDifferential => 'Possible diagnosis';

  @override
  String get statusRecordVerificationConfirmed => 'Confirmed';

  @override
  String get statusRecordVerificationRefuted => 'Ruled out';

  @override
  String get statusRecordVerificationEnteredInError => 'Entered in error';

  @override
  String get statusAppointmentStatusProposed => 'Proposed';

  @override
  String get statusAppointmentStatusPending => 'Pending';

  @override
  String get statusAppointmentStatusBooked => 'Booked';

  @override
  String get statusAppointmentStatusArrived => 'Arrived';

  @override
  String get statusAppointmentStatusFulfilled => 'Completed';

  @override
  String get statusAppointmentStatusCancelled => 'Cancelled';

  @override
  String get statusAppointmentStatusNoshow => 'Did not attend';

  @override
  String get statusAppointmentStatusEnteredInError => 'Entered in error';

  @override
  String get statusSyncStatusPending => 'Waiting to sync';

  @override
  String get statusSyncStatusProcessing => 'Syncing';

  @override
  String get statusSyncStatusSynced => 'Synced';

  @override
  String get statusSyncStatusFailed => 'Sync failed';

  @override
  String get otpPageTitle => 'Account Verification';

  @override
  String get otpPageHeading => 'Enter 6-Digit Code';

  @override
  String get otpVerify => 'Verify & Activate Account';

  @override
  String get otpIncomplete =>
      'Please enter all 6 digits of the verification code.';

  @override
  String get otpBack => 'Back to Login';

  @override
  String get otpResend => 'Resend Code';

  @override
  String otpResendCountdown(int seconds) {
    return 'Resend code in ${seconds}s';
  }

  @override
  String get wrongPortalMobile =>
      'Use the organization portal at healthdastaan.com or the admin portal at admin.healthdastaan.com, as appropriate for your account.';
}
