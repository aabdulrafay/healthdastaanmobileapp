// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Urdu (`ur`).
class AppLocalizationsUr extends AppLocalizations {
  AppLocalizationsUr([String locale = 'ur']) : super(locale);

  @override
  String get appTitle => 'صحت داستان';

  @override
  String get tabHome => 'ہوم';

  @override
  String get tabBookOfLife => 'کتابِ زندگی';

  @override
  String get tabMentalHealth => 'ذہنی صحت';

  @override
  String get tabDoctors => 'معالجین';

  @override
  String get tabProfile => 'پروفائل';

  @override
  String get systemStatusTitle => 'سسٹم کی صورتحال';

  @override
  String get systemStatusSubtitle => 'بیک اینڈ اور منسلک سروسز کی جانچ';

  @override
  String get backendService => 'بیک اینڈ ریسٹ اے پی آئی';

  @override
  String get databaseService => 'پوسٹگریس ڈیٹا بیس';

  @override
  String get aiService => 'مصنوعی ذہانت سروس';

  @override
  String get statusOperational => 'فعال اور درست';

  @override
  String get statusDegraded => 'جزوی طور پر فعال';

  @override
  String get statusDown => 'غیر فعال / بند';

  @override
  String get statusUnknown => 'نامعلوم';

  @override
  String get refreshStatus => 'تازہ ترین جانچ کریں';

  @override
  String get checkingStatus => 'سروسز کا رابطہ چیک ہو رہا ہے...';

  @override
  String get offlineBannerMessage =>
      'انٹرنیٹ رابطہ موجود نہیں ہے۔ آف لائن موڈ فعال ہے۔';

  @override
  String get languageLabel => 'زبان';

  @override
  String get english => 'English';

  @override
  String get urdu => 'اردو';

  @override
  String get romanUrdu => 'Roman Urdu';

  @override
  String get environmentLabel => 'ماحول';

  @override
  String get apiBaseUrlLabel => 'اے پی آئی یو آر ایل';

  @override
  String get placeholderScreenContent => 'یہ ماڈیول اس وقت زیرِ تکمیل ہے۔';

  @override
  String get retry => 'دوبارہ کوشش کریں';

  @override
  String get unexpectedError =>
      'ایک غیر متوقع مسئلہ پیش آیا۔ براہِ کرم دوبارہ کوشش کیجیے۔';

  @override
  String get phrTitle => 'ذاتی طبی ریکارڈ';

  @override
  String get vitalsTitle => 'حیاتیاتی علامات';

  @override
  String get addVital => 'علامت درج کریں';

  @override
  String get conditionsTitle => 'طبی مسائل و تشخیص';

  @override
  String get addCondition => 'مسئلہ شامل کریں';

  @override
  String get medicationsTitle => 'ادویات';

  @override
  String get addMedication => 'دوا شامل کریں';

  @override
  String get allergiesTitle => 'ایلرجی';

  @override
  String get addAllergy => 'ایلرجی شامل کریں';

  @override
  String get documentsTitle => 'طبی دستاویزات و رپورٹس';

  @override
  String get uploadDocument => 'دستاویز اپ لوڈ کریں';

  @override
  String get patientProfileTitle => 'مریض کا پروفائل';

  @override
  String get noRecordsFound => 'اس زمرے میں کوئی ریکارڈ موجود نہیں۔';
}

/// The translations for Urdu, using the Latin script (`ur_Latn`).
class AppLocalizationsUrLatn extends AppLocalizationsUr {
  AppLocalizationsUrLatn() : super('ur_Latn');

  @override
  String get appTitle => 'HealthDastaan';

  @override
  String get tabHome => 'Home';

  @override
  String get tabBookOfLife => 'Kitab-e-Zindagi';

  @override
  String get tabMentalHealth => 'Zehni Sehat';

  @override
  String get tabDoctors => 'Doctors';

  @override
  String get tabProfile => 'Profile';

  @override
  String get systemStatusTitle => 'System Ki Soorathal';

  @override
  String get systemStatusSubtitle => 'API aur Services Ka Rabta';

  @override
  String get backendService => 'Backend REST API';

  @override
  String get databaseService => 'PostgreSQL Database';

  @override
  String get aiService => 'AI Health Service';

  @override
  String get statusOperational => 'Theek Kaam Kar Raha Hai';

  @override
  String get statusDegraded => 'Kharabi Hai';

  @override
  String get statusDown => 'Band Hai';

  @override
  String get statusUnknown => 'Maloom Nahi';

  @override
  String get refreshStatus => 'Dobara Check Karein';

  @override
  String get checkingStatus => 'Services ka rabta check ho raha hai...';

  @override
  String get offlineBannerMessage =>
      'Internet connection nahi hai. Offline mode chal raha hai.';

  @override
  String get languageLabel => 'Zuban';

  @override
  String get english => 'English';

  @override
  String get urdu => 'Urdu (اردو)';

  @override
  String get romanUrdu => 'Roman Urdu';

  @override
  String get environmentLabel => 'Environment';

  @override
  String get apiBaseUrlLabel => 'API Base URL';

  @override
  String get placeholderScreenContent => 'Yeh feature abhi tayyar ho raha hai.';

  @override
  String get retry => 'Dobara Koshish Karein';

  @override
  String get unexpectedError =>
      'Koi ghair mutawaqqe masla paish aya hai. Baraye meherbani dobara koshish karein.';

  @override
  String get phrTitle => 'Zaati Tibbi Record';

  @override
  String get vitalsTitle => 'Hayatiati Alamaat';

  @override
  String get addVital => 'Vital Sign Darj Karein';

  @override
  String get conditionsTitle => 'Tibbi Masail & Tashkhees';

  @override
  String get addCondition => 'Condition Shamil Karein';

  @override
  String get medicationsTitle => 'Adviyat';

  @override
  String get addMedication => 'Dawa Shamil Karein';

  @override
  String get allergiesTitle => 'Allergies';

  @override
  String get addAllergy => 'Allergy Shamil Karein';

  @override
  String get documentsTitle => 'Tibbi Dastavezat & Reports';

  @override
  String get uploadDocument => 'Document Upload Karein';

  @override
  String get patientProfileTitle => 'Patient Profile';

  @override
  String get noRecordsFound => 'Is category mein koi record nahi mila.';
}
