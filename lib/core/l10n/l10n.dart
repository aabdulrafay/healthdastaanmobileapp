import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:healthdastaan/core/l10n/generated/app_localizations.dart';

export 'package:healthdastaan/core/l10n/generated/app_localizations.dart';

/// Supported language options in the app.
enum AppLanguage {
  english(Locale('en'), 'English'),
  urdu(Locale('ur'), 'اردو'),
  romanUrdu(Locale.fromSubtags(languageCode: 'ur', scriptCode: 'Latn'), 'Roman Urdu');

  const AppLanguage(this.locale, this.nativeLabel);

  final Locale locale;
  final String nativeLabel;

  /// Whether this language uses RTL text direction (Urdu in Arabic script).
  bool get isRtl => locale.languageCode == 'ur' && locale.scriptCode != 'Latn';

  /// Whether this language requires the Noto Nastaliq Urdu font.
  bool get usesNastaliqFont => isRtl;

  static AppLanguage fromLocale(Locale locale) {
    if (locale.languageCode == 'ur') {
      if (locale.scriptCode == 'Latn') {
        return AppLanguage.romanUrdu;
      }
      return AppLanguage.urdu;
    }
    return AppLanguage.english;
  }
}

/// Manages and persists active locale state.
class LocaleNotifier extends Notifier<Locale> {
  @override
  Locale build() {
    // Default to English initially
    return const Locale('en');
  }

  Locale get locale => state;
  set locale(Locale newLocale) {
    state = newLocale;
  }

  AppLanguage get language => AppLanguage.fromLocale(state);
  set language(AppLanguage language) {
    state = language.locale;
  }
}

/// Provider exposing the current [Locale].
final localeProvider = NotifierProvider<LocaleNotifier, Locale>(LocaleNotifier.new);

/// Extension on [BuildContext] for concise access to [AppLocalizations].
extension LocalizationContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);

  /// Returns true if the current locale is Urdu (Arabic script, RTL).
  bool get isUrduRtl {
    final locale = Localizations.localeOf(this);
    return locale.languageCode == 'ur' && locale.scriptCode != 'Latn';
  }
}
