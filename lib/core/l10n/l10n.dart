import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:healthdastaan/core/l10n/generated/app_localizations.dart';

export 'package:healthdastaan/core/l10n/generated/app_localizations.dart';

/// Supported language options in the app (English strictly).
enum AppLanguage {
  english(Locale('en'), 'English');

  const AppLanguage(this.locale, this.nativeLabel);

  final Locale locale;
  final String nativeLabel;

  bool get isRtl => false;
  bool get usesNastaliqFont => false;

  static AppLanguage fromLocale(Locale locale) {
    return AppLanguage.english;
  }
}

/// Manages and persists active locale state.
class LocaleNotifier extends Notifier<Locale> {
  @override
  Locale build() {
    return const Locale('en');
  }

  Locale get locale => state;
  set locale(Locale newLocale) {
    state = const Locale('en');
  }

  AppLanguage get language => AppLanguage.english;
  set language(AppLanguage language) {
    state = const Locale('en');
  }
}

/// Provider exposing the current [Locale].
final localeProvider = NotifierProvider<LocaleNotifier, Locale>(LocaleNotifier.new);

/// Extension on [BuildContext] for concise access to [AppLocalizations].
extension LocalizationContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);

  bool get isUrduRtl => false;
}
