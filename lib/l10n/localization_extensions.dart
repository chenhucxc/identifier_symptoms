import 'package:flutter/widgets.dart';
import 'package:identifier_symptoms/l10n/generated/app_localizations.dart';

extension AppLocalizationLookup on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

extension AppLocalizationLabels on AppLocalizations {
  String sourceLabel(String sourceName) {
    return switch (sourceName) {
      'builtIn' => sourceBuiltIn,
      'user' => sourceUser,
      'imported' => sourceImported,
      _ => sourceName,
    };
  }

  String categoryLabel(String categoryName) {
    return switch (categoryName) {
      'circulation' => categoryCirculation,
      'endocrine' => categoryEndocrine,
      'urinary' => categoryUrinary,
      'spineSkin' => categorySpineSkin,
      _ => categoryName,
    };
  }

  String conditionTypeLabel(String typeName) {
    return switch (typeName) {
      'disease' => conditionTypeDisease,
      'symptomPattern' => conditionTypeSymptomPattern,
      'dietLifestyle' => conditionTypeDietLifestyle,
      'developmental' => conditionTypeDevelopmental,
      'medication' => conditionTypeMedication,
      'environment' => conditionTypeEnvironment,
      _ => typeName,
    };
  }

  String bodySystemLabel(String systemName) {
    return switch (systemName) {
      'cardiovascular' => bodySystemCardiovascular,
      'respiratory' => bodySystemRespiratory,
      'endocrineMetabolic' => bodySystemEndocrineMetabolic,
      'urinary' => bodySystemUrinary,
      'digestive' => bodySystemDigestive,
      'skinSpine' => bodySystemSkinSpine,
      'nervous' => bodySystemNervous,
      'general' => bodySystemGeneral,
      _ => systemName,
    };
  }

  String urgencyLabel(String urgencyName) {
    return switch (urgencyName) {
      'routine' => urgencyRoutine,
      'soon' => urgencySoon,
      'urgent' => urgencyUrgent,
      'emergency' => urgencyEmergency,
      _ => urgencyName,
    };
  }
}
