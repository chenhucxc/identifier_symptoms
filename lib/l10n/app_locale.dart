import 'package:flutter/widgets.dart';
import 'package:identifier_symptoms/l10n/generated/app_localizations.dart';

const Locale defaultAppLocale = Locale('zh');

Locale resolveAppLocale(Locale? locale) {
  final languageCode = locale?.languageCode.toLowerCase();
  for (final supportedLocale in AppLocalizations.supportedLocales) {
    if (supportedLocale.languageCode == languageCode) {
      return supportedLocale;
    }
  }
  return defaultAppLocale;
}
