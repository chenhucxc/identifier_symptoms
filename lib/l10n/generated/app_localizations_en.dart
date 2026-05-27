// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Symptom Trace';

  @override
  String get home => 'Home';

  @override
  String get upload => 'Upload';

  @override
  String get database => 'Database';

  @override
  String get profile => 'Profile';

  @override
  String get brandName => 'Trace';

  @override
  String get brandSubtitle => 'Trace possible causes from symptom clues';

  @override
  String get localDatabaseTooltip => 'Local database';

  @override
  String get describeObservation => 'Describe what you noticed';

  @override
  String get symptomInputHint =>
      'For example: shaky hands, blue lips, strong urine smell...';

  @override
  String get medicalDisclaimer =>
      'Results are clues only. Seek urgent care for severe symptoms.';

  @override
  String get search => 'Search';

  @override
  String get localKnowledgeSynced => 'Local knowledge base synced';

  @override
  String get syncSummary =>
      '2,418 symptom, diet, lifestyle, and condition clues';

  @override
  String get update => 'Update';

  @override
  String get possibleClues => 'Possible clues';

  @override
  String itemCount(int count) {
    return '$count items';
  }

  @override
  String matchScore(int score) {
    return 'Match $score';
  }

  @override
  String get noResultTitle => 'No clues found yet';

  @override
  String get noResultBody =>
      'Try adding body area, color, smell, duration, or possible trigger.';

  @override
  String get importFile => 'Import file';

  @override
  String get exportShare => 'Export and share';

  @override
  String get refresh => 'Refresh';

  @override
  String importedCount(int count) {
    return 'Imported $count items';
  }

  @override
  String importFailed(Object error) {
    return 'Import failed: $error';
  }

  @override
  String get exportShareOpened => 'Export file opened in share sheet';

  @override
  String get exportShareFileText => 'Symptom Trace knowledge export';

  @override
  String exportFailed(Object error) {
    return 'Export failed: $error';
  }

  @override
  String get readingLocalDatabase => 'Reading local database';

  @override
  String get sqliteLocalDatabase => 'SQLite local knowledge base';

  @override
  String get openingLocalDatabase => 'Opening the local database file.';

  @override
  String databaseSummary(int count) {
    return '$count clues saved. Import JSON files or export and share them.';
  }

  @override
  String get uploadSymptom => 'Upload symptom';

  @override
  String get save => 'Save';

  @override
  String get symptomInfo => 'Symptom info';

  @override
  String get draft => 'Draft';

  @override
  String get conditionName => 'Condition or clue name';

  @override
  String get conditionNameRequired => 'Enter a condition or clue name';

  @override
  String get clueCategory => 'Clue category';

  @override
  String get symptomDescription => 'Symptom description';

  @override
  String get symptomDescriptionRequired => 'Enter symptom description';

  @override
  String get possibleTrigger => 'Possible trigger';

  @override
  String get warningSigns => 'Warning signs';

  @override
  String get keywords => 'Keywords';

  @override
  String get keywordsHelper => 'Separate with commas for local search.';

  @override
  String get symptomImages => 'Symptom images';

  @override
  String get submitToLocalReview => 'Save to local review queue';

  @override
  String get savedToLocalDatabase =>
      'Saved locally. You can export it from Database.';

  @override
  String get editSearchableSymptom => 'Edit a searchable symptom';

  @override
  String imageSlotSummary(int count) {
    return '$count image slots added. Text and images are saved locally first.';
  }

  @override
  String get addImage => 'Add image';

  @override
  String get albumOrCamera => 'Gallery or camera';

  @override
  String symptomImageNumber(int index) {
    return 'Symptom image $index';
  }

  @override
  String get continueObserve => 'Keep observing and add more details.';

  @override
  String warningPrefix(String value) {
    return 'Watch for: $value';
  }

  @override
  String symptomAndTrigger(String symptom, String trigger) {
    return 'Symptoms: $symptom\nPossible trigger: $trigger';
  }

  @override
  String get searchHistory => 'Search history';

  @override
  String get myUploads => 'My uploads';

  @override
  String get privacyAndData => 'Privacy and data';

  @override
  String get localUser => 'Local user';

  @override
  String get localUserSubtitle =>
      'Drafts, favorites, and searches are stored on this device first.';

  @override
  String get searches => 'Searches';

  @override
  String get drafts => 'Drafts';

  @override
  String get pendingReview => 'Pending';

  @override
  String get sourceBuiltIn => 'Built-in';

  @override
  String get sourceUser => 'User edited';

  @override
  String get sourceImported => 'Imported';

  @override
  String get conditionType => 'Knowledge type';

  @override
  String get bodySystem => 'Body system';

  @override
  String get urgencyLevel => 'Risk level';

  @override
  String get redFlagsLabel => 'Red flags';

  @override
  String get possibleCausesLabel => 'Possible causes';

  @override
  String get referencesLabel => 'References';

  @override
  String get contributorLabel => 'Contributor';

  @override
  String get contributorName => 'Contributor username';

  @override
  String get contributorNameHelper =>
      'Shown with user-contributed content. You can leave it empty.';

  @override
  String get referenceLinks => 'Reference / source links';

  @override
  String get referenceLinksHelper =>
      'One link per line. Only http or https links are saved for traceability.';

  @override
  String get conditionTypeDisease => 'Disease';

  @override
  String get conditionTypeSymptomPattern => 'Symptom pattern';

  @override
  String get conditionTypeDietLifestyle => 'Diet / lifestyle';

  @override
  String get conditionTypeDevelopmental => 'Developmental / structure clue';

  @override
  String get conditionTypeMedication => 'Medication / supplement';

  @override
  String get conditionTypeEnvironment => 'Environmental trigger';

  @override
  String get bodySystemCardiovascular => 'Cardiovascular / circulation';

  @override
  String get bodySystemRespiratory => 'Respiratory';

  @override
  String get bodySystemEndocrineMetabolic => 'Endocrine / metabolic';

  @override
  String get bodySystemUrinary => 'Urinary';

  @override
  String get bodySystemDigestive => 'Digestive / diet';

  @override
  String get bodySystemSkinSpine => 'Skin / spine';

  @override
  String get bodySystemNervous => 'Nervous system';

  @override
  String get bodySystemGeneral => 'General / mixed';

  @override
  String get urgencyRoutine => 'Observe';

  @override
  String get urgencySoon => 'See a clinician';

  @override
  String get urgencyUrgent => 'Seek care soon';

  @override
  String get urgencyEmergency => 'Emergency';

  @override
  String get categoryCirculation => 'Circulation / oxygen clue';

  @override
  String get categoryEndocrine => 'Metabolic / endocrine clue';

  @override
  String get categoryUrinary => 'Urinary / diet clue';

  @override
  String get categorySpineSkin => 'Skin / spine clue';
}
