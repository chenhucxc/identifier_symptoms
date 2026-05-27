import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_zh.dart';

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
    Locale('zh'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In zh, this message translates to:
  /// **'究源'**
  String get appTitle;

  /// No description provided for @home.
  ///
  /// In zh, this message translates to:
  /// **'首页'**
  String get home;

  /// No description provided for @upload.
  ///
  /// In zh, this message translates to:
  /// **'上传'**
  String get upload;

  /// No description provided for @database.
  ///
  /// In zh, this message translates to:
  /// **'知识库'**
  String get database;

  /// No description provided for @profile.
  ///
  /// In zh, this message translates to:
  /// **'我的'**
  String get profile;

  /// No description provided for @brandName.
  ///
  /// In zh, this message translates to:
  /// **'究源'**
  String get brandName;

  /// No description provided for @brandSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'从症状线索追溯可能原因'**
  String get brandSubtitle;

  /// No description provided for @localDatabaseTooltip.
  ///
  /// In zh, this message translates to:
  /// **'本地库'**
  String get localDatabaseTooltip;

  /// No description provided for @describeObservation.
  ///
  /// In zh, this message translates to:
  /// **'描述你的观察'**
  String get describeObservation;

  /// No description provided for @symptomInputHint.
  ///
  /// In zh, this message translates to:
  /// **'例如：手抖、嘴唇发紫、尿味大、腰椎汗毛旺盛...'**
  String get symptomInputHint;

  /// No description provided for @medicalDisclaimer.
  ///
  /// In zh, this message translates to:
  /// **'结果仅作线索整理，急重症请及时就医。'**
  String get medicalDisclaimer;

  /// No description provided for @search.
  ///
  /// In zh, this message translates to:
  /// **'检索'**
  String get search;

  /// No description provided for @localKnowledgeSynced.
  ///
  /// In zh, this message translates to:
  /// **'本地知识库已同步'**
  String get localKnowledgeSynced;

  /// No description provided for @syncSummary.
  ///
  /// In zh, this message translates to:
  /// **'2,418 条症状、饮食、生活习惯与疾病线索'**
  String get syncSummary;

  /// No description provided for @update.
  ///
  /// In zh, this message translates to:
  /// **'更新'**
  String get update;

  /// No description provided for @possibleClues.
  ///
  /// In zh, this message translates to:
  /// **'可能线索'**
  String get possibleClues;

  /// No description provided for @itemCount.
  ///
  /// In zh, this message translates to:
  /// **'{count} 项'**
  String itemCount(int count);

  /// No description provided for @matchScore.
  ///
  /// In zh, this message translates to:
  /// **'匹配 {score}'**
  String matchScore(int score);

  /// No description provided for @noResultTitle.
  ///
  /// In zh, this message translates to:
  /// **'暂时没有命中线索'**
  String get noResultTitle;

  /// No description provided for @noResultBody.
  ///
  /// In zh, this message translates to:
  /// **'可以换成更具体的部位、颜色、气味、持续时间或诱因。'**
  String get noResultBody;

  /// No description provided for @importFile.
  ///
  /// In zh, this message translates to:
  /// **'导入文件'**
  String get importFile;

  /// No description provided for @exportShare.
  ///
  /// In zh, this message translates to:
  /// **'导出分享'**
  String get exportShare;

  /// No description provided for @refresh.
  ///
  /// In zh, this message translates to:
  /// **'刷新'**
  String get refresh;

  /// No description provided for @importedCount.
  ///
  /// In zh, this message translates to:
  /// **'已导入 {count} 条知识'**
  String importedCount(int count);

  /// No description provided for @importFailed.
  ///
  /// In zh, this message translates to:
  /// **'导入失败：{error}'**
  String importFailed(Object error);

  /// No description provided for @exportShareOpened.
  ///
  /// In zh, this message translates to:
  /// **'导出文件已打开分享面板'**
  String get exportShareOpened;

  /// No description provided for @exportShareFileText.
  ///
  /// In zh, this message translates to:
  /// **'究源知识库分享文件'**
  String get exportShareFileText;

  /// No description provided for @exportFailed.
  ///
  /// In zh, this message translates to:
  /// **'导出失败：{error}'**
  String exportFailed(Object error);

  /// No description provided for @readingLocalDatabase.
  ///
  /// In zh, this message translates to:
  /// **'正在读取本地数据库'**
  String get readingLocalDatabase;

  /// No description provided for @sqliteLocalDatabase.
  ///
  /// In zh, this message translates to:
  /// **'SQLite 本地知识库'**
  String get sqliteLocalDatabase;

  /// No description provided for @openingLocalDatabase.
  ///
  /// In zh, this message translates to:
  /// **'正在打开本机数据库文件。'**
  String get openingLocalDatabase;

  /// No description provided for @databaseSummary.
  ///
  /// In zh, this message translates to:
  /// **'当前保存 {count} 条线索，可导入 JSON，也可导出分享给别人。'**
  String databaseSummary(int count);

  /// No description provided for @uploadSymptom.
  ///
  /// In zh, this message translates to:
  /// **'上传症状'**
  String get uploadSymptom;

  /// No description provided for @save.
  ///
  /// In zh, this message translates to:
  /// **'保存'**
  String get save;

  /// No description provided for @symptomInfo.
  ///
  /// In zh, this message translates to:
  /// **'病症信息'**
  String get symptomInfo;

  /// No description provided for @draft.
  ///
  /// In zh, this message translates to:
  /// **'草稿'**
  String get draft;

  /// No description provided for @conditionName.
  ///
  /// In zh, this message translates to:
  /// **'病症或线索名称'**
  String get conditionName;

  /// No description provided for @conditionNameRequired.
  ///
  /// In zh, this message translates to:
  /// **'请输入病症或线索名称'**
  String get conditionNameRequired;

  /// No description provided for @clueCategory.
  ///
  /// In zh, this message translates to:
  /// **'线索分类'**
  String get clueCategory;

  /// No description provided for @symptomDescription.
  ///
  /// In zh, this message translates to:
  /// **'症状描述'**
  String get symptomDescription;

  /// No description provided for @symptomDescriptionRequired.
  ///
  /// In zh, this message translates to:
  /// **'请输入症状描述'**
  String get symptomDescriptionRequired;

  /// No description provided for @possibleTrigger.
  ///
  /// In zh, this message translates to:
  /// **'可能诱因'**
  String get possibleTrigger;

  /// No description provided for @warningSigns.
  ///
  /// In zh, this message translates to:
  /// **'需要警惕的伴随表现'**
  String get warningSigns;

  /// No description provided for @keywords.
  ///
  /// In zh, this message translates to:
  /// **'关键词'**
  String get keywords;

  /// No description provided for @keywordsHelper.
  ///
  /// In zh, this message translates to:
  /// **'用顿号或逗号分隔，便于本地检索命中。'**
  String get keywordsHelper;

  /// No description provided for @symptomImages.
  ///
  /// In zh, this message translates to:
  /// **'症状图片'**
  String get symptomImages;

  /// No description provided for @submitToLocalReview.
  ///
  /// In zh, this message translates to:
  /// **'提交到本地待审核库'**
  String get submitToLocalReview;

  /// No description provided for @savedToLocalDatabase.
  ///
  /// In zh, this message translates to:
  /// **'已保存到本地知识库，可在知识库页导出分享'**
  String get savedToLocalDatabase;

  /// No description provided for @editSearchableSymptom.
  ///
  /// In zh, this message translates to:
  /// **'编辑一条可检索症状'**
  String get editSearchableSymptom;

  /// No description provided for @imageSlotSummary.
  ///
  /// In zh, this message translates to:
  /// **'已添加 {count} 张图片槽，文字和图片会先进入本地草稿。'**
  String imageSlotSummary(int count);

  /// No description provided for @addImage.
  ///
  /// In zh, this message translates to:
  /// **'添加图片'**
  String get addImage;

  /// No description provided for @albumOrCamera.
  ///
  /// In zh, this message translates to:
  /// **'相册或拍照'**
  String get albumOrCamera;

  /// No description provided for @symptomImageNumber.
  ///
  /// In zh, this message translates to:
  /// **'症状图片 {index}'**
  String symptomImageNumber(int index);

  /// No description provided for @continueObserve.
  ///
  /// In zh, this message translates to:
  /// **'持续观察并补充更多症状细节。'**
  String get continueObserve;

  /// No description provided for @warningPrefix.
  ///
  /// In zh, this message translates to:
  /// **'需要警惕：{value}'**
  String warningPrefix(String value);

  /// No description provided for @symptomAndTrigger.
  ///
  /// In zh, this message translates to:
  /// **'症状表现：{symptom}\n可能诱因：{trigger}'**
  String symptomAndTrigger(String symptom, String trigger);

  /// No description provided for @searchHistory.
  ///
  /// In zh, this message translates to:
  /// **'检索记录'**
  String get searchHistory;

  /// No description provided for @myUploads.
  ///
  /// In zh, this message translates to:
  /// **'我的上传'**
  String get myUploads;

  /// No description provided for @privacyAndData.
  ///
  /// In zh, this message translates to:
  /// **'隐私与数据'**
  String get privacyAndData;

  /// No description provided for @localUser.
  ///
  /// In zh, this message translates to:
  /// **'本地用户'**
  String get localUser;

  /// No description provided for @localUserSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'草稿、收藏和检索记录优先保存在本机。'**
  String get localUserSubtitle;

  /// No description provided for @searches.
  ///
  /// In zh, this message translates to:
  /// **'检索'**
  String get searches;

  /// No description provided for @drafts.
  ///
  /// In zh, this message translates to:
  /// **'草稿'**
  String get drafts;

  /// No description provided for @pendingReview.
  ///
  /// In zh, this message translates to:
  /// **'待审核'**
  String get pendingReview;

  /// No description provided for @sourceBuiltIn.
  ///
  /// In zh, this message translates to:
  /// **'内置'**
  String get sourceBuiltIn;

  /// No description provided for @sourceUser.
  ///
  /// In zh, this message translates to:
  /// **'用户编辑'**
  String get sourceUser;

  /// No description provided for @sourceImported.
  ///
  /// In zh, this message translates to:
  /// **'导入'**
  String get sourceImported;

  /// No description provided for @conditionType.
  ///
  /// In zh, this message translates to:
  /// **'知识类型'**
  String get conditionType;

  /// No description provided for @bodySystem.
  ///
  /// In zh, this message translates to:
  /// **'身体系统'**
  String get bodySystem;

  /// No description provided for @urgencyLevel.
  ///
  /// In zh, this message translates to:
  /// **'风险等级'**
  String get urgencyLevel;

  /// No description provided for @redFlagsLabel.
  ///
  /// In zh, this message translates to:
  /// **'危险信号'**
  String get redFlagsLabel;

  /// No description provided for @possibleCausesLabel.
  ///
  /// In zh, this message translates to:
  /// **'可能原因'**
  String get possibleCausesLabel;

  /// No description provided for @referencesLabel.
  ///
  /// In zh, this message translates to:
  /// **'参考来源'**
  String get referencesLabel;

  /// No description provided for @contributorLabel.
  ///
  /// In zh, this message translates to:
  /// **'贡献者'**
  String get contributorLabel;

  /// No description provided for @contributorName.
  ///
  /// In zh, this message translates to:
  /// **'贡献者用户名'**
  String get contributorName;

  /// No description provided for @contributorNameHelper.
  ///
  /// In zh, this message translates to:
  /// **'用于展示这条内容由谁贡献，可留空。'**
  String get contributorNameHelper;

  /// No description provided for @referenceLinks.
  ///
  /// In zh, this message translates to:
  /// **'参考文献/来源链接'**
  String get referenceLinks;

  /// No description provided for @referenceLinksHelper.
  ///
  /// In zh, this message translates to:
  /// **'每行一个链接，仅保存 http 或 https 链接，便于追溯来源。'**
  String get referenceLinksHelper;

  /// No description provided for @conditionTypeDisease.
  ///
  /// In zh, this message translates to:
  /// **'疾病'**
  String get conditionTypeDisease;

  /// No description provided for @conditionTypeSymptomPattern.
  ///
  /// In zh, this message translates to:
  /// **'症状组合'**
  String get conditionTypeSymptomPattern;

  /// No description provided for @conditionTypeDietLifestyle.
  ///
  /// In zh, this message translates to:
  /// **'饮食/生活方式'**
  String get conditionTypeDietLifestyle;

  /// No description provided for @conditionTypeDevelopmental.
  ///
  /// In zh, this message translates to:
  /// **'发育/结构线索'**
  String get conditionTypeDevelopmental;

  /// No description provided for @conditionTypeMedication.
  ///
  /// In zh, this message translates to:
  /// **'药物/补充剂'**
  String get conditionTypeMedication;

  /// No description provided for @conditionTypeEnvironment.
  ///
  /// In zh, this message translates to:
  /// **'环境诱因'**
  String get conditionTypeEnvironment;

  /// No description provided for @bodySystemCardiovascular.
  ///
  /// In zh, this message translates to:
  /// **'心血管/循环'**
  String get bodySystemCardiovascular;

  /// No description provided for @bodySystemRespiratory.
  ///
  /// In zh, this message translates to:
  /// **'呼吸'**
  String get bodySystemRespiratory;

  /// No description provided for @bodySystemEndocrineMetabolic.
  ///
  /// In zh, this message translates to:
  /// **'内分泌/代谢'**
  String get bodySystemEndocrineMetabolic;

  /// No description provided for @bodySystemUrinary.
  ///
  /// In zh, this message translates to:
  /// **'泌尿'**
  String get bodySystemUrinary;

  /// No description provided for @bodySystemDigestive.
  ///
  /// In zh, this message translates to:
  /// **'消化/饮食'**
  String get bodySystemDigestive;

  /// No description provided for @bodySystemSkinSpine.
  ///
  /// In zh, this message translates to:
  /// **'皮肤/脊柱'**
  String get bodySystemSkinSpine;

  /// No description provided for @bodySystemNervous.
  ///
  /// In zh, this message translates to:
  /// **'神经'**
  String get bodySystemNervous;

  /// No description provided for @bodySystemGeneral.
  ///
  /// In zh, this message translates to:
  /// **'全身/综合'**
  String get bodySystemGeneral;

  /// No description provided for @urgencyRoutine.
  ///
  /// In zh, this message translates to:
  /// **'可观察'**
  String get urgencyRoutine;

  /// No description provided for @urgencySoon.
  ///
  /// In zh, this message translates to:
  /// **'建议就诊'**
  String get urgencySoon;

  /// No description provided for @urgencyUrgent.
  ///
  /// In zh, this message translates to:
  /// **'尽快就医'**
  String get urgencyUrgent;

  /// No description provided for @urgencyEmergency.
  ///
  /// In zh, this message translates to:
  /// **'急症'**
  String get urgencyEmergency;

  /// No description provided for @categoryCirculation.
  ///
  /// In zh, this message translates to:
  /// **'循环/缺氧线索'**
  String get categoryCirculation;

  /// No description provided for @categoryEndocrine.
  ///
  /// In zh, this message translates to:
  /// **'代谢/内分泌线索'**
  String get categoryEndocrine;

  /// No description provided for @categoryUrinary.
  ///
  /// In zh, this message translates to:
  /// **'泌尿/饮食线索'**
  String get categoryUrinary;

  /// No description provided for @categorySpineSkin.
  ///
  /// In zh, this message translates to:
  /// **'皮肤/脊柱线索'**
  String get categorySpineSkin;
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
      <String>['en', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
