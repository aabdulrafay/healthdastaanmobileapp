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
}
