import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class KnowledgeItem {
  const KnowledgeItem({
    required this.id,
    required this.title,
    required this.category,
    required this.conditionType,
    required this.bodySystem,
    required this.urgency,
    required this.summary,
    required this.keywords,
    required this.commonSymptoms,
    required this.redFlags,
    required this.possibleCauses,
    required this.selfCare,
    required this.reason,
    required this.nextStep,
    required this.source,
    this.referenceLinks = const [],
    this.contributorName = '',
    this.imagePaths = const [],
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String title;
  final SymptomCategory category;
  final ConditionType conditionType;
  final BodySystem bodySystem;
  final UrgencyLevel urgency;
  final String summary;
  final List<String> keywords;
  final List<String> commonSymptoms;
  final List<String> redFlags;
  final List<String> possibleCauses;
  final String selfCare;
  final String reason;
  final String nextStep;
  final KnowledgeSource source;
  final List<String> referenceLinks;
  final String contributorName;
  final List<String> imagePaths;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  KnowledgeItem copyWith({
    String? id,
    String? title,
    SymptomCategory? category,
    ConditionType? conditionType,
    BodySystem? bodySystem,
    UrgencyLevel? urgency,
    String? summary,
    List<String>? keywords,
    List<String>? commonSymptoms,
    List<String>? redFlags,
    List<String>? possibleCauses,
    String? selfCare,
    String? reason,
    String? nextStep,
    KnowledgeSource? source,
    List<String>? referenceLinks,
    String? contributorName,
    List<String>? imagePaths,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return KnowledgeItem(
      id: id ?? this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      conditionType: conditionType ?? this.conditionType,
      bodySystem: bodySystem ?? this.bodySystem,
      urgency: urgency ?? this.urgency,
      summary: summary ?? this.summary,
      keywords: keywords ?? this.keywords,
      commonSymptoms: commonSymptoms ?? this.commonSymptoms,
      redFlags: redFlags ?? this.redFlags,
      possibleCauses: possibleCauses ?? this.possibleCauses,
      selfCare: selfCare ?? this.selfCare,
      reason: reason ?? this.reason,
      nextStep: nextStep ?? this.nextStep,
      source: source ?? this.source,
      referenceLinks: referenceLinks ?? this.referenceLinks,
      contributorName: contributorName ?? this.contributorName,
      imagePaths: imagePaths ?? this.imagePaths,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, Object?> toDatabaseMap() {
    return {
      'id': id,
      'title': title,
      'category': category.name,
      'condition_type': conditionType.name,
      'body_system': bodySystem.name,
      'urgency': urgency.name,
      'summary': summary,
      'keywords': jsonEncode(keywords),
      'common_symptoms': jsonEncode(commonSymptoms),
      'red_flags': jsonEncode(redFlags),
      'possible_causes': jsonEncode(possibleCauses),
      'self_care': selfCare,
      'reason': reason,
      'next_step': nextStep,
      'source': source.name,
      'reference_links': jsonEncode(referenceLinks),
      'contributor_name': contributorName,
      'image_paths': jsonEncode(imagePaths),
      'created_at': createdAt?.millisecondsSinceEpoch,
      'updated_at': updatedAt?.millisecondsSinceEpoch,
    };
  }

  Map<String, Object?> toExportJson() {
    return {
      'id': id,
      'title': title,
      'category': category.name,
      'conditionType': conditionType.name,
      'bodySystem': bodySystem.name,
      'urgency': urgency.name,
      'summary': summary,
      'keywords': keywords,
      'commonSymptoms': commonSymptoms,
      'redFlags': redFlags,
      'possibleCauses': possibleCauses,
      'selfCare': selfCare,
      'reason': reason,
      'nextStep': nextStep,
      'source': source.name,
      'referenceLinks': referenceLinks,
      'contributorName': contributorName,
      'imagePaths': imagePaths,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  static KnowledgeItem fromDatabaseMap(Map<String, Object?> map) {
    return KnowledgeItem(
      id: map['id'] as String,
      title: map['title'] as String,
      category: SymptomCategory.fromName(map['category'] as String?),
      conditionType: ConditionType.fromName(map['condition_type'] as String?),
      bodySystem: BodySystem.fromName(map['body_system'] as String?),
      urgency: UrgencyLevel.fromName(map['urgency'] as String?),
      summary: map['summary'] as String? ?? map['reason'] as String? ?? '',
      keywords: _decodeStringList(map['keywords']),
      commonSymptoms: _decodeStringList(map['common_symptoms']),
      redFlags: _decodeStringList(map['red_flags']),
      possibleCauses: _decodeStringList(map['possible_causes']),
      selfCare: map['self_care'] as String? ?? '',
      reason: map['reason'] as String,
      nextStep: map['next_step'] as String,
      source: KnowledgeSource.fromName(map['source'] as String?),
      referenceLinks: _decodeStringList(map['reference_links']),
      contributorName: map['contributor_name'] as String? ?? '',
      imagePaths: _decodeStringList(map['image_paths']),
      createdAt: _dateFromMillis(map['created_at']),
      updatedAt: _dateFromMillis(map['updated_at']),
    );
  }

  static KnowledgeItem fromExportJson(Map<String, Object?> json) {
    return KnowledgeItem(
      id: (json['id'] as String?)?.trim().isNotEmpty == true
          ? json['id'] as String
          : 'imported_${DateTime.now().microsecondsSinceEpoch}',
      title: json['title'] as String? ?? '',
      category: SymptomCategory.fromName(json['category'] as String?),
      conditionType: ConditionType.fromName(json['conditionType'] as String?),
      bodySystem: BodySystem.fromName(json['bodySystem'] as String?),
      urgency: UrgencyLevel.fromName(json['urgency'] as String?),
      summary: json['summary'] as String? ?? json['reason'] as String? ?? '',
      keywords: _coerceStringList(json['keywords']),
      commonSymptoms: _coerceStringList(json['commonSymptoms']),
      redFlags: _coerceStringList(json['redFlags']),
      possibleCauses: _coerceStringList(json['possibleCauses']),
      selfCare: json['selfCare'] as String? ?? '',
      reason: json['reason'] as String? ?? '',
      nextStep: json['nextStep'] as String? ?? '',
      source: KnowledgeSource.fromName(json['source'] as String?),
      referenceLinks: _coerceStringList(json['referenceLinks']),
      contributorName: json['contributorName'] as String? ?? '',
      imagePaths: _coerceStringList(json['imagePaths']),
      createdAt: _dateFromIso(json['createdAt']),
      updatedAt: _dateFromIso(json['updatedAt']),
    );
  }

  static List<String> _decodeStringList(Object? value) {
    if (value is! String || value.isEmpty) return const [];
    return _coerceStringList(jsonDecode(value));
  }

  static List<String> _coerceStringList(Object? value) {
    if (value is! List) return const [];
    return value
        .whereType<Object>()
        .map((item) => item.toString().trim())
        .where((item) => item.isNotEmpty)
        .toList();
  }

  static DateTime? _dateFromMillis(Object? value) {
    if (value is! int) return null;
    return DateTime.fromMillisecondsSinceEpoch(value);
  }

  static DateTime? _dateFromIso(Object? value) {
    if (value is! String || value.isEmpty) return null;
    return DateTime.tryParse(value);
  }
}

class SymptomMatch {
  const SymptomMatch({
    required this.item,
    required this.score,
    required this.hitKeywords,
  });

  final KnowledgeItem item;
  final int score;
  final Set<String> hitKeywords;
}

enum KnowledgeSource {
  builtIn('内置'),
  user('用户编辑'),
  imported('导入');

  const KnowledgeSource(this.label);

  final String label;

  static KnowledgeSource fromName(String? name) {
    return KnowledgeSource.values.firstWhere(
      (source) => source.name == name,
      orElse: () => KnowledgeSource.imported,
    );
  }
}

enum SymptomCategory {
  circulation('循环/缺氧线索', Icons.favorite_rounded, Color(0xFFB54747)),
  endocrine('代谢/内分泌线索', Icons.bolt_rounded, Color(0xFF8E6C1F)),
  urinary('泌尿/饮食线索', Icons.water_drop_rounded, Color(0xFF3377B8)),
  spineSkin('皮肤/脊柱线索', Icons.accessibility_new_rounded, Color(0xFF6D5BA6));

  const SymptomCategory(this.label, this.icon, this.color);

  final String label;
  final IconData icon;
  final Color color;

  static SymptomCategory fromName(String? name) {
    return SymptomCategory.values.firstWhere(
      (category) => category.name == name,
      orElse: () => SymptomCategory.endocrine,
    );
  }
}

enum ConditionType {
  disease('疾病'),
  symptomPattern('症状组合'),
  dietLifestyle('饮食/生活方式'),
  developmental('发育/结构线索'),
  medication('药物/补充剂'),
  environment('环境诱因');

  const ConditionType(this.label);

  final String label;

  static ConditionType fromName(String? name) {
    return ConditionType.values.firstWhere(
      (type) => type.name == name,
      orElse: () => ConditionType.symptomPattern,
    );
  }
}

enum BodySystem {
  cardiovascular('心血管/循环'),
  respiratory('呼吸'),
  endocrineMetabolic('内分泌/代谢'),
  urinary('泌尿'),
  digestive('消化/饮食'),
  skinSpine('皮肤/脊柱'),
  nervous('神经'),
  general('全身/综合');

  const BodySystem(this.label);

  final String label;

  static BodySystem fromName(String? name) {
    return BodySystem.values.firstWhere(
      (system) => system.name == name,
      orElse: () => BodySystem.general,
    );
  }
}

enum UrgencyLevel {
  routine('可观察', Color(0xFF2E7D6B)),
  soon('建议就诊', Color(0xFF8E6C1F)),
  urgent('尽快就医', Color(0xFFB54747)),
  emergency('急症', Color(0xFFD32F2F));

  const UrgencyLevel(this.label, this.color);

  final String label;
  final Color color;

  static UrgencyLevel fromName(String? name) {
    return UrgencyLevel.values.firstWhere(
      (level) => level.name == name,
      orElse: () => UrgencyLevel.routine,
    );
  }
}

class KnowledgeExportBundle {
  const KnowledgeExportBundle({required this.exportedAt, required this.items});

  final DateTime exportedAt;
  final List<KnowledgeItem> items;

  Map<String, Object?> toJson() {
    return {
      'schema': 'identifier_symptoms.knowledge.v3',
      'exportedAt': exportedAt.toIso8601String(),
      'items': items.map((item) => item.toExportJson()).toList(),
    };
  }

  String toPrettyJson() {
    return const JsonEncoder.withIndent('  ').convert(toJson());
  }

  static KnowledgeExportBundle fromJsonString(String content) {
    final decoded = jsonDecode(content);
    if (decoded is! Map<String, Object?> ||
        !{
          'identifier_symptoms.knowledge.v1',
          'identifier_symptoms.knowledge.v2',
          'identifier_symptoms.knowledge.v3',
        }.contains(decoded['schema'])) {
      throw const FormatException('不支持的知识库文件格式');
    }

    final rawItems = decoded['items'];
    if (rawItems is! List) {
      throw const FormatException('知识库文件缺少 items');
    }

    return KnowledgeExportBundle(
      exportedAt:
          DateTime.tryParse(decoded['exportedAt'] as String? ?? '') ??
          DateTime.now(),
      items: rawItems
          .whereType<Map>()
          .map((item) => KnowledgeItem.fromExportJson(item.cast()))
          .where((item) => item.title.trim().isNotEmpty)
          .toList(),
    );
  }
}

class KnowledgeSeedBundle {
  const KnowledgeSeedBundle({required this.version, required this.items});

  final String version;
  final List<KnowledgeItem> items;

  static KnowledgeSeedBundle fromJsonString(String content) {
    final decoded = jsonDecode(content);
    if (decoded is! Map<String, Object?> ||
        decoded['schema'] != 'identifier_symptoms.seed.v1') {
      throw const FormatException('不支持的内置知识库资源格式');
    }

    final version = decoded['datasetVersion'] as String?;
    final rawItems = decoded['items'];
    if (version == null || version.trim().isEmpty || rawItems is! List) {
      throw const FormatException('内置知识库资源缺少版本或条目');
    }

    return KnowledgeSeedBundle(
      version: version,
      items: rawItems
          .whereType<Map>()
          .map((item) => KnowledgeItem.fromExportJson(item.cast()))
          .where((item) => item.title.trim().isNotEmpty)
          .map((item) => item.copyWith(source: KnowledgeSource.builtIn))
          .toList(),
    );
  }
}

class SymptomKnowledgeAsset {
  static const path = 'assets/data/symptom_knowledge_zh.json';

  static Future<KnowledgeSeedBundle> load() async {
    final content = await rootBundle.loadString(path);
    return KnowledgeSeedBundle.fromJsonString(content);
  }
}

class CommonDiseaseKnowledgeAsset {
  static const path =
      'assets/data/medical/symptom_knowledge_common_zh_import.json';

  static Future<CommonDiseaseKnowledgeBundle> load() async {
    final content = await rootBundle.loadString(path);
    return CommonDiseaseKnowledgeBundle.fromJsonString(content);
  }
}

class DiagnosticSymptomKnowledgeAsset {
  static const path =
      'assets/data/medical/symptom_knowledge_diagnostics_v2_import.json';

  static Future<CommonDiseaseKnowledgeBundle> load() async {
    final content = await rootBundle.loadString(path);
    return CommonDiseaseKnowledgeBundle.fromJsonString(content);
  }
}

class DiagnosticRelation {
  const DiagnosticRelation({
    required this.id,
    required this.symptomId,
    required this.symptomTitle,
    required this.conditionTitle,
    required this.cue,
  });

  final String id;
  final String symptomId;
  final String symptomTitle;
  final String conditionTitle;
  final String cue;

  static DiagnosticRelation fromJson(Map<String, Object?> json) {
    return DiagnosticRelation(
      id: json['id'] as String,
      symptomId: json['symptom_id'] as String,
      symptomTitle: json['symptom_title'] as String,
      conditionTitle: json['condition_title'] as String,
      cue: json['cue'] as String,
    );
  }
}

class DiagnosticRelationAsset {
  static const path =
      'assets/data/medical/diagnostic_symptom_condition_relations_v2.json';

  static Future<Map<String, List<DiagnosticRelation>>> loadBySymptomId() async {
    final content = await rootBundle.loadString(path);
    final decoded = jsonDecode(content);
    if (decoded is! Map<String, Object?> ||
        decoded['schema'] != 'identifier_symptoms.diagnostic_relations.v2') {
      throw const FormatException('诊断学关系文件格式无效');
    }
    final rawItems = decoded['items'];
    if (rawItems is! List) {
      throw const FormatException('诊断学关系文件缺少 items');
    }

    final grouped = <String, List<DiagnosticRelation>>{};
    for (final raw in rawItems.whereType<Map>()) {
      final relation = DiagnosticRelation.fromJson(raw.cast());
      grouped.putIfAbsent(relation.symptomId, () => []).add(relation);
    }
    return grouped;
  }
}

class DiagnosticFeature {
  const DiagnosticFeature({
    required this.id,
    required this.symptomId,
    required this.symptomTitle,
    required this.dimension,
    required this.label,
    required this.cue,
  });

  final String id;
  final String symptomId;
  final String symptomTitle;
  final String dimension;
  final String label;
  final String cue;

  static DiagnosticFeature fromJson(Map<String, Object?> json) {
    return DiagnosticFeature(
      id: json['id'] as String,
      symptomId: json['symptom_id'] as String,
      symptomTitle: json['symptom_title'] as String,
      dimension: json['dimension'] as String,
      label: json['label'] as String,
      cue: json['cue'] as String,
    );
  }
}

class DiagnosticFeatureAsset {
  static const path = 'assets/data/medical/diagnostic_symptom_features_v3.json';

  static Future<Map<String, List<DiagnosticFeature>>> loadBySymptomId() async {
    final content = await rootBundle.loadString(path);
    final decoded = jsonDecode(content);
    if (decoded is! Map<String, Object?> ||
        decoded['schema'] != 'identifier_symptoms.diagnostic_features.v3') {
      throw const FormatException('诊断学特征文件格式无效');
    }
    final rawItems = decoded['items'];
    if (rawItems is! List) {
      throw const FormatException('诊断学特征文件缺少 items');
    }

    final grouped = <String, List<DiagnosticFeature>>{};
    for (final raw in rawItems.whereType<Map>()) {
      final feature = DiagnosticFeature.fromJson(raw.cast());
      grouped.putIfAbsent(feature.symptomId, () => []).add(feature);
    }
    return grouped;
  }
}

class CommonDiseaseKnowledgeBundle {
  const CommonDiseaseKnowledgeBundle({
    required this.version,
    required this.bundle,
    required this.rawJson,
  });

  final String version;
  final KnowledgeExportBundle bundle;
  final String rawJson;

  static CommonDiseaseKnowledgeBundle fromJsonString(String content) {
    final decoded = jsonDecode(content);
    if (decoded is! Map<String, Object?>) {
      throw const FormatException('常见病知识库文件格式无效');
    }

    final version = decoded['datasetVersion'] as String?;
    if (version == null || version.trim().isEmpty) {
      throw const FormatException('常见病知识库文件缺少 datasetVersion');
    }

    return CommonDiseaseKnowledgeBundle(
      version: version,
      bundle: KnowledgeExportBundle.fromJsonString(content),
      rawJson: content,
    );
  }
}

class CommonDiseaseSyncRecord {
  const CommonDiseaseSyncRecord({
    required this.id,
    required this.version,
    required this.itemCount,
    required this.syncedAt,
    required this.isCurrent,
  });

  final int id;
  final String version;
  final int itemCount;
  final DateTime syncedAt;
  final bool isCurrent;
}

class DiagnosticSymptomSyncRecord {
  const DiagnosticSymptomSyncRecord({
    required this.id,
    required this.version,
    required this.itemCount,
    required this.syncedAt,
    required this.isCurrent,
  });

  final int id;
  final String version;
  final int itemCount;
  final DateTime syncedAt;
  final bool isCurrent;
}

class SymptomKnowledgeBase {
  static List<SymptomMatch> searchInItems(
    List<KnowledgeItem> items,
    String query,
  ) {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) return const [];

    final matches = <SymptomMatch>[];
    for (final item in items) {
      final hits = item.keywords
          .where((keyword) => normalized.contains(keyword.toLowerCase()))
          .toSet();
      final titleHit = normalized.contains(item.title.toLowerCase());
      final symptomHits = item.commonSymptoms
          .where((symptom) => normalized.contains(symptom.toLowerCase()))
          .toSet();
      final causeHits = item.possibleCauses
          .where((cause) => normalized.contains(cause.toLowerCase()))
          .toSet();
      final redFlagHits = item.redFlags
          .where((flag) => normalized.contains(flag.toLowerCase()))
          .toSet();
      final score =
          hits.length * 24 +
          symptomHits.length * 18 +
          causeHits.length * 12 +
          redFlagHits.length * 18 +
          (titleHit ? 12 : 0);

      if (score > 0) {
        matches.add(
          SymptomMatch(
            item: item,
            score: score.clamp(1, 99),
            hitKeywords: {
              ...hits,
              ...symptomHits,
              ...causeHits,
              ...redFlagHits,
            },
          ),
        );
      }
    }

    matches.sort((a, b) => b.score.compareTo(a.score));
    return matches;
  }
}

class SymptomDatabaseRepository {
  SymptomDatabaseRepository._();

  static final SymptomDatabaseRepository instance =
      SymptomDatabaseRepository._();

  static const _databaseName = 'identifier_symptoms.db';
  static const _databaseVersion = 7;
  static const _tableItems = 'symptom_items';
  static const _tableMeta = 'symptom_meta';
  static const _tableCommonSyncHistory = 'common_sync_history';
  static const _tableDiagnosticSyncHistory = 'diagnostic_sync_history';
  static const _seedVersionKey = 'builtin_seed_version';
  static const _commonVersionKey = 'common_disease_version';
  static const _diagnosticVersionKey = 'diagnostic_symptom_version';
  static const _commonHistoryIdKey = 'common_disease_history_id';
  static const _diagnosticHistoryIdKey = 'diagnostic_symptom_history_id';

  Database? _database;

  Future<Database> get _db async {
    final existing = _database;
    if (existing != null) return existing;

    final databasesPath = await getDatabasesPath();
    final databasePath = p.join(databasesPath, _databaseName);
    final database = await openDatabase(
      databasePath,
      version: _databaseVersion,
      onCreate: (db, version) async {
        await _createSchema(db);
      },
      onUpgrade: (db, oldVersion, version) async {
        if (oldVersion < 2) {
          await _upgradeToV2(db);
        }
        if (oldVersion < 3) {
          await _upgradeToV3(db);
        }
        if (oldVersion < 4) {
          await _createMetaTable(db);
        }
        if (oldVersion < 5) {
          await _createCommonSyncHistoryTable(db);
        }
        if (oldVersion < 6) {
          await _upgradeCommonSyncHistoryToV6(db);
        }
        if (oldVersion < 7) {
          await _createDiagnosticSyncHistoryTable(db);
        }
      },
    );
    _database = database;
    await _seedBuiltInItems(database);
    return database;
  }

  Future<void> prepare() async {
    await _db;
  }

  Future<List<KnowledgeItem>> allItems() async {
    final db = await _db;
    final rows = await db.query(_tableItems, orderBy: 'updated_at DESC, title');
    return rows.map(KnowledgeItem.fromDatabaseMap).toList();
  }

  Future<List<KnowledgeItem>> pagedItems({
    SymptomCategory? category,
    required int limit,
    required int offset,
  }) async {
    final db = await _db;
    final rows = await db.query(
      _tableItems,
      where: category == null ? null : 'category = ?',
      whereArgs: category == null ? null : [category.name],
      orderBy: 'updated_at DESC, title',
      limit: limit,
      offset: offset,
    );
    return rows.map(KnowledgeItem.fromDatabaseMap).toList();
  }

  Future<List<String>> keywordSuggestions({int limit = 8}) async {
    final items = await pagedItems(limit: 80, offset: 0);
    final candidates = <String>{};
    for (final item in items) {
      candidates.addAll(item.commonSymptoms);
      candidates.addAll(item.keywords);
    }

    final suggestions =
        candidates
            .map((keyword) => keyword.trim())
            .where((keyword) => keyword.length >= 2 && keyword.length <= 8)
            .where((keyword) => !keyword.contains('或'))
            .toList()
          ..shuffle();

    return suggestions.take(limit).toList();
  }

  Future<List<KnowledgeItem>> userEditableItems() async {
    final db = await _db;
    final rows = await db.query(
      _tableItems,
      where: 'source != ?',
      whereArgs: [KnowledgeSource.builtIn.name],
      orderBy: 'updated_at DESC, title',
    );
    return rows.map(KnowledgeItem.fromDatabaseMap).toList();
  }

  Future<List<SymptomMatch>> search(String query) async {
    final items = await allItems();
    return SymptomKnowledgeBase.searchInItems(items, query);
  }

  Future<void> saveUserItem(KnowledgeItem item) async {
    final db = await _db;
    final now = DateTime.now();
    final itemToSave = item.copyWith(
      id: item.id.isEmpty ? 'user_${now.microsecondsSinceEpoch}' : item.id,
      source: KnowledgeSource.user,
      createdAt: item.createdAt ?? now,
      updatedAt: now,
    );
    await db.insert(
      _tableItems,
      itemToSave.toDatabaseMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<int> importBundle(KnowledgeExportBundle bundle) async {
    final db = await _db;
    var imported = 0;
    final now = DateTime.now();
    await db.transaction((txn) async {
      for (final item in bundle.items) {
        final source = item.source == KnowledgeSource.builtIn
            ? KnowledgeSource.imported
            : item.source;
        final itemToImport = item.copyWith(
          id: 'imported_${item.id}_${now.microsecondsSinceEpoch}_$imported',
          source: source,
          createdAt: item.createdAt ?? now,
          updatedAt: now,
        );
        await txn.insert(
          _tableItems,
          itemToImport.toDatabaseMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
        imported += 1;
      }
    });
    return imported;
  }

  Future<int> syncCommonDiseaseKnowledge() async {
    final db = await _db;
    final asset = await CommonDiseaseKnowledgeAsset.load();
    final now = DateTime.now();
    await db.transaction((txn) async {
      await _applyCommonDiseaseBundle(txn, asset.bundle, now);
      final historyId = await txn.insert(_tableCommonSyncHistory, {
        'version': asset.version,
        'item_count': asset.bundle.items.length,
        'synced_at': now.millisecondsSinceEpoch,
        'payload_json': asset.rawJson,
      });
      await txn.insert(_tableMeta, {
        'key': _commonVersionKey,
        'value': asset.version,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
      await txn.insert(_tableMeta, {
        'key': _commonHistoryIdKey,
        'value': historyId.toString(),
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    });

    return asset.bundle.items.length;
  }

  Future<int> syncDiagnosticSymptomKnowledge() async {
    final db = await _db;
    final asset = await DiagnosticSymptomKnowledgeAsset.load();
    final now = DateTime.now();
    await db.transaction((txn) async {
      await txn.delete(
        _tableItems,
        where: 'id GLOB ? AND source != ?',
        whereArgs: ['diagnostic_*', KnowledgeSource.user.name],
      );
      await _applyImportedBundle(
        txn,
        asset.bundle,
        now,
        fallbackIdPrefix: 'diagnostic',
      );
      final historyId = await txn.insert(_tableDiagnosticSyncHistory, {
        'version': asset.version,
        'item_count': asset.bundle.items.length,
        'synced_at': now.millisecondsSinceEpoch,
        'payload_json': asset.rawJson,
      });
      await txn.insert(_tableMeta, {
        'key': _diagnosticVersionKey,
        'value': asset.version,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
      await txn.insert(_tableMeta, {
        'key': _diagnosticHistoryIdKey,
        'value': historyId.toString(),
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    });
    return asset.bundle.items.length;
  }

  Future<KnowledgeExportBundle> exportBundle({bool userOnly = true}) async {
    final items = userOnly ? await userEditableItems() : await allItems();
    return KnowledgeExportBundle(exportedAt: DateTime.now(), items: items);
  }

  Future<int> count() async {
    final db = await _db;
    final result = await db.rawQuery(
      'SELECT COUNT(*) AS count FROM $_tableItems',
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<int> countByCategory(SymptomCategory? category) async {
    final db = await _db;
    final result = category == null
        ? await db.rawQuery('SELECT COUNT(*) AS count FROM $_tableItems')
        : await db.rawQuery(
            'SELECT COUNT(*) AS count FROM $_tableItems WHERE category = ?',
            [category.name],
          );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<int> countCommonDiseaseKnowledge() async {
    final db = await _db;
    final result = await db.rawQuery(
      'SELECT COUNT(*) AS count FROM $_tableItems WHERE id GLOB ?',
      ['common_*'],
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<int> countDiagnosticSymptomKnowledge() async {
    final db = await _db;
    final result = await db.rawQuery(
      'SELECT COUNT(*) AS count FROM $_tableItems WHERE id GLOB ?',
      ['diagnostic_*'],
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<int> countBySource(KnowledgeSource source) async {
    final db = await _db;
    final result = await db.rawQuery(
      'SELECT COUNT(*) AS count FROM $_tableItems WHERE source = ?',
      [source.name],
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<String?> currentCommonDiseaseVersion() async {
    return _metaValue(_commonVersionKey);
  }

  Future<String?> currentDiagnosticSymptomVersion() async {
    return _metaValue(_diagnosticVersionKey);
  }

  Future<List<CommonDiseaseSyncRecord>> commonDiseaseSyncHistory() async {
    final db = await _db;
    final currentRecordId = await _currentHistoryId(
      historyIdKey: _commonHistoryIdKey,
      historyTable: _tableCommonSyncHistory,
      versionKey: _commonVersionKey,
    );
    final rows = await db.query(
      _tableCommonSyncHistory,
      columns: ['id', 'version', 'item_count', 'synced_at'],
      orderBy: 'synced_at DESC, id DESC',
    );
    return rows
        .map(
          (row) => CommonDiseaseSyncRecord(
            id: row['id'] as int,
            version: row['version'] as String,
            itemCount: row['item_count'] as int,
            syncedAt: DateTime.fromMillisecondsSinceEpoch(
              row['synced_at'] as int,
            ),
            isCurrent: row['id'] == currentRecordId,
          ),
        )
        .toList();
  }

  Future<List<DiagnosticSymptomSyncRecord>>
  diagnosticSymptomSyncHistory() async {
    final db = await _db;
    final currentRecordId = await _currentHistoryId(
      historyIdKey: _diagnosticHistoryIdKey,
      historyTable: _tableDiagnosticSyncHistory,
      versionKey: _diagnosticVersionKey,
    );
    final rows = await db.query(
      _tableDiagnosticSyncHistory,
      columns: ['id', 'version', 'item_count', 'synced_at'],
      orderBy: 'synced_at DESC, id DESC',
    );
    return rows
        .map(
          (row) => DiagnosticSymptomSyncRecord(
            id: row['id'] as int,
            version: row['version'] as String,
            itemCount: row['item_count'] as int,
            syncedAt: DateTime.fromMillisecondsSinceEpoch(
              row['synced_at'] as int,
            ),
            isCurrent: row['id'] == currentRecordId,
          ),
        )
        .toList();
  }

  Future<int> rollbackCommonDiseaseKnowledge(int historyId) async {
    final db = await _db;
    final rows = await db.query(
      _tableCommonSyncHistory,
      where: 'id = ?',
      whereArgs: [historyId],
      limit: 1,
    );
    if (rows.isEmpty) throw StateError('找不到要回退的同步记录');

    final row = rows.single;
    final snapshot = CommonDiseaseKnowledgeBundle.fromJsonString(
      row['payload_json'] as String,
    );
    final now = DateTime.now();
    await db.transaction((txn) async {
      await _applyCommonDiseaseBundle(txn, snapshot.bundle, now);
      await txn.insert(_tableMeta, {
        'key': _commonVersionKey,
        'value': snapshot.version,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
      await txn.insert(_tableMeta, {
        'key': _commonHistoryIdKey,
        'value': historyId.toString(),
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    });
    return snapshot.bundle.items.length;
  }

  Future<int> rollbackDiagnosticSymptomKnowledge(int historyId) async {
    final db = await _db;
    final rows = await db.query(
      _tableDiagnosticSyncHistory,
      where: 'id = ?',
      whereArgs: [historyId],
      limit: 1,
    );
    if (rows.isEmpty) throw StateError('找不到要回退的同步记录');

    final row = rows.single;
    final snapshot = CommonDiseaseKnowledgeBundle.fromJsonString(
      row['payload_json'] as String,
    );
    final now = DateTime.now();
    await db.transaction((txn) async {
      await txn.delete(
        _tableItems,
        where: 'id GLOB ? AND source != ?',
        whereArgs: ['diagnostic_*', KnowledgeSource.user.name],
      );
      await _applyImportedBundle(
        txn,
        snapshot.bundle,
        now,
        fallbackIdPrefix: 'diagnostic',
      );
      await txn.insert(_tableMeta, {
        'key': _diagnosticVersionKey,
        'value': snapshot.version,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
      await txn.insert(_tableMeta, {
        'key': _diagnosticHistoryIdKey,
        'value': historyId.toString(),
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    });
    return snapshot.bundle.items.length;
  }

  Future<void> _createSchema(Database db) async {
    await db.execute('''
      CREATE TABLE $_tableItems (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        category TEXT NOT NULL,
        condition_type TEXT NOT NULL,
        body_system TEXT NOT NULL,
        urgency TEXT NOT NULL,
        summary TEXT NOT NULL,
        keywords TEXT NOT NULL,
        common_symptoms TEXT NOT NULL,
        red_flags TEXT NOT NULL,
        possible_causes TEXT NOT NULL,
        self_care TEXT NOT NULL,
        reason TEXT NOT NULL,
        next_step TEXT NOT NULL,
        source TEXT NOT NULL,
        reference_links TEXT NOT NULL,
        contributor_name TEXT NOT NULL,
        image_paths TEXT NOT NULL,
        created_at INTEGER,
        updated_at INTEGER
      )
    ''');
    await _createMetaTable(db);
    await _createCommonSyncHistoryTable(db);
    await _createDiagnosticSyncHistoryTable(db);
  }

  Future<void> _createMetaTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS $_tableMeta (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');
  }

  Future<void> _createCommonSyncHistoryTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS $_tableCommonSyncHistory (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        version TEXT NOT NULL,
        item_count INTEGER NOT NULL,
        synced_at INTEGER NOT NULL,
        payload_json TEXT NOT NULL
      )
    ''');
  }

  Future<void> _createDiagnosticSyncHistoryTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS $_tableDiagnosticSyncHistory (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        version TEXT NOT NULL,
        item_count INTEGER NOT NULL,
        synced_at INTEGER NOT NULL,
        payload_json TEXT NOT NULL
      )
    ''');
  }

  Future<void> _upgradeCommonSyncHistoryToV6(Database db) async {
    await db.execute(
      'ALTER TABLE $_tableCommonSyncHistory RENAME TO common_sync_history_v5',
    );
    await _createCommonSyncHistoryTable(db);
    await db.execute('''
      INSERT INTO $_tableCommonSyncHistory (
        id, version, item_count, synced_at, payload_json
      )
      SELECT id, version, item_count, synced_at, payload_json
      FROM common_sync_history_v5
    ''');
    await db.execute('DROP TABLE common_sync_history_v5');
  }

  Future<void> _applyCommonDiseaseBundle(
    DatabaseExecutor db,
    KnowledgeExportBundle bundle,
    DateTime now,
  ) async {
    await db.delete(
      _tableItems,
      where: 'id GLOB ? AND source != ?',
      whereArgs: ['common_*', KnowledgeSource.user.name],
    );
    await _applyImportedBundle(db, bundle, now, fallbackIdPrefix: 'common');
  }

  Future<void> _applyImportedBundle(
    DatabaseExecutor db,
    KnowledgeExportBundle bundle,
    DateTime now, {
    required String fallbackIdPrefix,
  }) async {
    var synced = 0;
    for (final item in bundle.items) {
      await db.insert(
        _tableItems,
        item
            .copyWith(
              id: item.id.trim().isEmpty
                  ? '${fallbackIdPrefix}_${now.microsecondsSinceEpoch}_$synced'
                  : item.id,
              source: KnowledgeSource.imported,
              createdAt: item.createdAt ?? now,
              updatedAt: now,
            )
            .toDatabaseMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      synced += 1;
    }
  }

  Future<String?> _metaValue(String key) async {
    final db = await _db;
    final rows = await db.query(
      _tableMeta,
      columns: ['value'],
      where: 'key = ?',
      whereArgs: [key],
      limit: 1,
    );
    return rows.isEmpty ? null : rows.first['value'] as String;
  }

  Future<int?> _currentHistoryId({
    required String historyIdKey,
    required String historyTable,
    required String versionKey,
  }) async {
    final rawHistoryId = await _metaValue(historyIdKey);
    final parsedHistoryId = int.tryParse(rawHistoryId ?? '');
    if (parsedHistoryId != null) return parsedHistoryId;

    final currentVersion = await _metaValue(versionKey);
    if (currentVersion == null) return null;

    final db = await _db;
    final rows = await db.query(
      historyTable,
      columns: ['id'],
      where: 'version = ?',
      whereArgs: [currentVersion],
      orderBy: 'synced_at DESC, id DESC',
      limit: 1,
    );
    return rows.isEmpty ? null : rows.first['id'] as int;
  }

  Future<void> _upgradeToV2(Database db) async {
    final columns = await db.rawQuery('PRAGMA table_info($_tableItems)');
    final existingNames = columns.map((column) => column['name']).toSet();

    Future<void> addColumn(String name, String definition) async {
      if (existingNames.contains(name)) return;
      await db.execute('ALTER TABLE $_tableItems ADD COLUMN $name $definition');
    }

    await addColumn(
      'condition_type',
      "TEXT NOT NULL DEFAULT '${ConditionType.symptomPattern.name}'",
    );
    await addColumn(
      'body_system',
      "TEXT NOT NULL DEFAULT '${BodySystem.general.name}'",
    );
    await addColumn(
      'urgency',
      "TEXT NOT NULL DEFAULT '${UrgencyLevel.routine.name}'",
    );
    await addColumn('summary', "TEXT NOT NULL DEFAULT ''");
    await addColumn('common_symptoms', "TEXT NOT NULL DEFAULT '[]'");
    await addColumn('red_flags', "TEXT NOT NULL DEFAULT '[]'");
    await addColumn('possible_causes', "TEXT NOT NULL DEFAULT '[]'");
    await addColumn('self_care', "TEXT NOT NULL DEFAULT ''");
  }

  Future<void> _upgradeToV3(Database db) async {
    final columns = await db.rawQuery('PRAGMA table_info($_tableItems)');
    final existingNames = columns.map((column) => column['name']).toSet();

    Future<void> addColumn(String name, String definition) async {
      if (existingNames.contains(name)) return;
      await db.execute('ALTER TABLE $_tableItems ADD COLUMN $name $definition');
    }

    await addColumn('reference_links', "TEXT NOT NULL DEFAULT '[]'");
    await addColumn('contributor_name', "TEXT NOT NULL DEFAULT ''");
  }

  Future<void> _seedBuiltInItems(Database db) async {
    await _createMetaTable(db);
    final seedBundle = await SymptomKnowledgeAsset.load();
    final rows = await db.query(
      _tableMeta,
      columns: ['value'],
      where: 'key = ?',
      whereArgs: [_seedVersionKey],
      limit: 1,
    );
    final currentSeedVersion = rows.isEmpty ? null : rows.first['value'];
    if (currentSeedVersion == seedBundle.version) return;

    final now = DateTime.now();
    await db.transaction((txn) async {
      await txn.delete(
        _tableItems,
        where: 'source = ?',
        whereArgs: [KnowledgeSource.builtIn.name],
      );
      for (final item in seedBundle.items) {
        await txn.insert(
          _tableItems,
          item
              .copyWith(
                source: KnowledgeSource.builtIn,
                createdAt: item.createdAt ?? now,
                updatedAt: now,
              )
              .toDatabaseMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
      await txn.insert(_tableMeta, {
        'key': _seedVersionKey,
        'value': seedBundle.version,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    });
  }
}
