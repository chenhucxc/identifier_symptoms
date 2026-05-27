import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:identifier_symptoms/features/database/symptom_knowledge_base.dart';
import 'package:identifier_symptoms/l10n/app_locale.dart';
import 'package:identifier_symptoms/l10n/generated/app_localizations_en.dart';
import 'package:identifier_symptoms/l10n/generated/app_localizations_zh.dart';
import 'package:identifier_symptoms/l10n/localization_extensions.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('searches symptom text from bundled knowledge asset', () async {
    final seedBundle = await SymptomKnowledgeAsset.load();
    final matches = SymptomKnowledgeBase.searchInItems(
      seedBundle.items,
      '尿味大，昨天吃了芦笋',
    );

    expect(matches.first.item.title, '饮食导致的尿液气味变化');
  });

  test('serializes and restores knowledge export bundle', () async {
    final seedBundle = await SymptomKnowledgeAsset.load();
    final bundle = KnowledgeExportBundle(
      exportedAt: DateTime(2026, 5, 11),
      items: [seedBundle.items.first],
    );

    final restored = KnowledgeExportBundle.fromJsonString(
      bundle.toPrettyJson(),
    );

    expect(restored.items.single.title, '外周循环或血氧不足');
    expect(restored.items.single.bodySystem, BodySystem.cardiovascular);
    expect(restored.items.single.urgency, UrgencyLevel.urgent);
    expect(restored.items.single.referenceLinks, isNotEmpty);
    expect(restored.toJson()['schema'], 'identifier_symptoms.knowledge.v3');
  });

  test('loads common disease import asset', () async {
    final asset = await CommonDiseaseKnowledgeAsset.load();

    expect(asset.version, '2026.05.13.1');
    expect(asset.bundle.items.length, 42);
    expect(asset.bundle.items.any((item) => item.title == '急性胃肠炎'), isTrue);
    expect(
      asset.bundle.items.any((item) => item.commonSymptoms.contains('腹泻')),
      isTrue,
    );
  });

  test('loads diagnostic symptom import asset', () async {
    final asset = await DiagnosticSymptomKnowledgeAsset.load();

    expect(asset.version, '2026.05.18.1');
    expect(asset.bundle.items.length, 35);
    expect(asset.bundle.items.any((item) => item.title == '发热'), isTrue);
    expect(
      asset.bundle.items.any((item) => item.id == 'diagnostic_fever'),
      isTrue,
    );
  });

  test('loads diagnostic symptom relation asset', () async {
    final relations = await DiagnosticRelationAsset.loadBySymptomId();
    final diagnosticAsset = await DiagnosticSymptomKnowledgeAsset.load();

    expect(relations['fever'], isNotEmpty);
    expect(
      relations['fever']!.any((relation) => relation.conditionTitle == '大叶性肺炎'),
      isTrue,
    );
    expect(
      diagnosticAsset.bundle.items.every(
        (item) =>
            relations.containsKey(item.id.replaceFirst('diagnostic_', '')),
      ),
      isTrue,
    );
  });

  test('loads diagnostic symptom feature asset', () async {
    final features = await DiagnosticFeatureAsset.loadBySymptomId();

    expect(features['fever'], isNotEmpty);
    expect(features['fever']!.any((feature) => feature.label == '高热'), isTrue);
    expect(
      features['dyspnea']!.any((feature) => feature.label == '吸气性'),
      isTrue,
    );
  });

  test('loads internal medicine app import bundle', () async {
    final content = await rootBundle.loadString(
      'assets/data/medical/symptom_knowledge_internal_medicine_v1_import.json',
    );
    final asset = CommonDiseaseKnowledgeBundle.fromJsonString(content);

    expect(asset.version, '2026.05.20.1');
    expect(asset.bundle.items.length, 256);
    expect(asset.bundle.items.any((item) => item.title == '慢性阻塞性肺疾病'), isTrue);
  });

  test('provides Chinese and English app copy', () {
    final zh = AppLocalizationsZh();
    final en = AppLocalizationsEn();

    expect(zh.appTitle, '究源');
    expect(en.appTitle, 'Symptom Trace');
    expect(zh.home, '首页');
    expect(en.home, 'Home');
    expect(resolveAppLocale(const Locale('ja')), const Locale('zh'));
    expect(resolveAppLocale(const Locale('fr')), const Locale('zh'));
    expect(zh.categoryLabel('urinary'), '泌尿/饮食线索');
    expect(en.categoryLabel('urinary'), 'Urinary / diet clue');
  });
}
