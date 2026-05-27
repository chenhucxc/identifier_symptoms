// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTitle => '究源';

  @override
  String get home => '首页';

  @override
  String get upload => '上传';

  @override
  String get database => '知识库';

  @override
  String get profile => '我的';

  @override
  String get brandName => '究源';

  @override
  String get brandSubtitle => '从症状线索追溯可能原因';

  @override
  String get localDatabaseTooltip => '本地库';

  @override
  String get describeObservation => '描述你的观察';

  @override
  String get symptomInputHint => '例如：手抖、嘴唇发紫、尿味大、腰椎汗毛旺盛...';

  @override
  String get medicalDisclaimer => '结果仅作线索整理，急重症请及时就医。';

  @override
  String get search => '检索';

  @override
  String get localKnowledgeSynced => '本地知识库已同步';

  @override
  String get syncSummary => '2,418 条症状、饮食、生活习惯与疾病线索';

  @override
  String get update => '更新';

  @override
  String get possibleClues => '可能线索';

  @override
  String itemCount(int count) {
    return '$count 项';
  }

  @override
  String matchScore(int score) {
    return '匹配 $score';
  }

  @override
  String get noResultTitle => '暂时没有命中线索';

  @override
  String get noResultBody => '可以换成更具体的部位、颜色、气味、持续时间或诱因。';

  @override
  String get importFile => '导入文件';

  @override
  String get exportShare => '导出分享';

  @override
  String get refresh => '刷新';

  @override
  String importedCount(int count) {
    return '已导入 $count 条知识';
  }

  @override
  String importFailed(Object error) {
    return '导入失败：$error';
  }

  @override
  String get exportShareOpened => '导出文件已打开分享面板';

  @override
  String get exportShareFileText => '究源知识库分享文件';

  @override
  String exportFailed(Object error) {
    return '导出失败：$error';
  }

  @override
  String get readingLocalDatabase => '正在读取本地数据库';

  @override
  String get sqliteLocalDatabase => 'SQLite 本地知识库';

  @override
  String get openingLocalDatabase => '正在打开本机数据库文件。';

  @override
  String databaseSummary(int count) {
    return '当前保存 $count 条线索，可导入 JSON，也可导出分享给别人。';
  }

  @override
  String get uploadSymptom => '上传症状';

  @override
  String get save => '保存';

  @override
  String get symptomInfo => '病症信息';

  @override
  String get draft => '草稿';

  @override
  String get conditionName => '病症或线索名称';

  @override
  String get conditionNameRequired => '请输入病症或线索名称';

  @override
  String get clueCategory => '线索分类';

  @override
  String get symptomDescription => '症状描述';

  @override
  String get symptomDescriptionRequired => '请输入症状描述';

  @override
  String get possibleTrigger => '可能诱因';

  @override
  String get warningSigns => '需要警惕的伴随表现';

  @override
  String get keywords => '关键词';

  @override
  String get keywordsHelper => '用顿号或逗号分隔，便于本地检索命中。';

  @override
  String get symptomImages => '症状图片';

  @override
  String get submitToLocalReview => '提交到本地待审核库';

  @override
  String get savedToLocalDatabase => '已保存到本地知识库，可在知识库页导出分享';

  @override
  String get editSearchableSymptom => '编辑一条可检索症状';

  @override
  String imageSlotSummary(int count) {
    return '已添加 $count 张图片槽，文字和图片会先进入本地草稿。';
  }

  @override
  String get addImage => '添加图片';

  @override
  String get albumOrCamera => '相册或拍照';

  @override
  String symptomImageNumber(int index) {
    return '症状图片 $index';
  }

  @override
  String get continueObserve => '持续观察并补充更多症状细节。';

  @override
  String warningPrefix(String value) {
    return '需要警惕：$value';
  }

  @override
  String symptomAndTrigger(String symptom, String trigger) {
    return '症状表现：$symptom\n可能诱因：$trigger';
  }

  @override
  String get searchHistory => '检索记录';

  @override
  String get myUploads => '我的上传';

  @override
  String get privacyAndData => '隐私与数据';

  @override
  String get localUser => '本地用户';

  @override
  String get localUserSubtitle => '草稿、收藏和检索记录优先保存在本机。';

  @override
  String get searches => '检索';

  @override
  String get drafts => '草稿';

  @override
  String get pendingReview => '待审核';

  @override
  String get sourceBuiltIn => '内置';

  @override
  String get sourceUser => '用户编辑';

  @override
  String get sourceImported => '导入';

  @override
  String get conditionType => '知识类型';

  @override
  String get bodySystem => '身体系统';

  @override
  String get urgencyLevel => '风险等级';

  @override
  String get redFlagsLabel => '危险信号';

  @override
  String get possibleCausesLabel => '可能原因';

  @override
  String get referencesLabel => '参考来源';

  @override
  String get contributorLabel => '贡献者';

  @override
  String get contributorName => '贡献者用户名';

  @override
  String get contributorNameHelper => '用于展示这条内容由谁贡献，可留空。';

  @override
  String get referenceLinks => '参考文献/来源链接';

  @override
  String get referenceLinksHelper => '每行一个链接，仅保存 http 或 https 链接，便于追溯来源。';

  @override
  String get conditionTypeDisease => '疾病';

  @override
  String get conditionTypeSymptomPattern => '症状组合';

  @override
  String get conditionTypeDietLifestyle => '饮食/生活方式';

  @override
  String get conditionTypeDevelopmental => '发育/结构线索';

  @override
  String get conditionTypeMedication => '药物/补充剂';

  @override
  String get conditionTypeEnvironment => '环境诱因';

  @override
  String get bodySystemCardiovascular => '心血管/循环';

  @override
  String get bodySystemRespiratory => '呼吸';

  @override
  String get bodySystemEndocrineMetabolic => '内分泌/代谢';

  @override
  String get bodySystemUrinary => '泌尿';

  @override
  String get bodySystemDigestive => '消化/饮食';

  @override
  String get bodySystemSkinSpine => '皮肤/脊柱';

  @override
  String get bodySystemNervous => '神经';

  @override
  String get bodySystemGeneral => '全身/综合';

  @override
  String get urgencyRoutine => '可观察';

  @override
  String get urgencySoon => '建议就诊';

  @override
  String get urgencyUrgent => '尽快就医';

  @override
  String get urgencyEmergency => '急症';

  @override
  String get categoryCirculation => '循环/缺氧线索';

  @override
  String get categoryEndocrine => '代谢/内分泌线索';

  @override
  String get categoryUrinary => '泌尿/饮食线索';

  @override
  String get categorySpineSkin => '皮肤/脊柱线索';
}
