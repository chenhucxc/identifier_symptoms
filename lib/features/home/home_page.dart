import 'package:flutter/material.dart';
import 'package:identifier_symptoms/features/database/reference_links.dart';
import 'package:identifier_symptoms/features/database/symptom_knowledge_base.dart';
import 'package:identifier_symptoms/features/home/diagnostic_relation_page.dart';
import 'package:identifier_symptoms/l10n/localization_extensions.dart';

class HomePage extends StatefulWidget {
  const HomePage({
    super.key,
    this.refreshRevision = 0,
    this.onKnowledgeUpdated,
    this.onOpenDatabase,
  });

  final int refreshRevision;
  final VoidCallback? onKnowledgeUpdated;
  final VoidCallback? onOpenDatabase;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _controller = TextEditingController(
    text: '手抖、嘴唇发紫，最近小便颜色偏红',
  );
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _resultSectionKey = GlobalKey();

  final SymptomDatabaseRepository _repository =
      SymptomDatabaseRepository.instance;
  List<SymptomMatch> _matches = const [];
  List<String> _suggestedKeywords = const [];
  Map<String, List<DiagnosticRelation>> _diagnosticRelations = const {};
  Map<String, List<DiagnosticFeature>> _diagnosticFeatures = const {};
  bool _loading = true;
  bool _syncingKnowledge = false;
  int _knowledgeCount = 0;
  int _commonDiseaseCount = 0;
  int _diagnosticSymptomCount = 0;
  String? _commonDiseaseVersion;

  @override
  void initState() {
    super.initState();
    _loadKnowledgeOverview();
    _search();
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant HomePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshRevision != widget.refreshRevision) {
      _loadKnowledgeOverview();
      _search();
    }
  }

  Future<void> _search() async {
    final matches = await _repository.search(_controller.text);
    if (!mounted) return;
    setState(() {
      _matches = matches;
      _loading = false;
    });
  }

  Future<void> _submitSearch() async {
    FocusManager.instance.primaryFocus?.unfocus();
    await _search();
    if (!mounted) return;

    final resultContext = _resultSectionKey.currentContext;
    if (resultContext == null) return;
    if (!resultContext.mounted) return;

    Scrollable.ensureVisible(
      resultContext,
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
      alignment: 0.05,
    );
  }

  Future<void> _loadKnowledgeOverview() async {
    final results = await Future.wait<Object?>([
      _repository.count(),
      _repository.countCommonDiseaseKnowledge(),
      _repository.countDiagnosticSymptomKnowledge(),
      _repository.keywordSuggestions(),
      _repository.currentCommonDiseaseVersion(),
      DiagnosticRelationAsset.loadBySymptomId(),
      DiagnosticFeatureAsset.loadBySymptomId(),
    ]);
    if (!mounted) return;
    setState(() {
      _knowledgeCount = results[0] as int;
      _commonDiseaseCount = results[1] as int;
      _diagnosticSymptomCount = results[2] as int;
      _suggestedKeywords = results[3] as List<String>;
      _commonDiseaseVersion = results[4] as String?;
      _diagnosticRelations =
          results[5] as Map<String, List<DiagnosticRelation>>;
      _diagnosticFeatures = results[6] as Map<String, List<DiagnosticFeature>>;
    });
  }

  Future<void> _syncCommonDiseaseKnowledge() async {
    if (_syncingKnowledge) return;
    setState(() {
      _syncingKnowledge = true;
    });

    try {
      final commonCount = await _repository.syncCommonDiseaseKnowledge();
      final diagnosticCount = await _repository
          .syncDiagnosticSymptomKnowledge();
      await _loadKnowledgeOverview();
      await _search();
      if (!mounted) return;
      widget.onKnowledgeUpdated?.call();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('已同步 $commonCount 条常见病知识、$diagnosticCount 条诊断学症状主题'),
        ),
      );
    } on Object catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('同步失败：$error')));
    } finally {
      if (mounted) {
        setState(() {
          _syncingKnowledge = false;
        });
      }
    }
  }

  void _toggleKeyword(String keyword) {
    final current = _controller.text.trim();
    final next = current.contains(keyword)
        ? current.replaceAll(keyword, '').replaceAll('、、', '、').trim()
        : current.isEmpty
        ? keyword
        : '$current、$keyword';
    _controller.text = next;
    _controller.selection = TextSelection.collapsed(offset: next.length);
    _search();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: CustomScrollView(
        controller: _scrollController,
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _AppHeader(onOpenDatabase: widget.onOpenDatabase),
                  const SizedBox(height: 24),
                  _SearchPanel(
                    controller: _controller,
                    onSearch: _submitSearch,
                    onChanged: (_) => _search(),
                  ),
                  const SizedBox(height: 16),
                  _KeywordWrap(
                    selectedText: _controller.text,
                    keywords: _suggestedKeywords,
                    onKeywordTap: _toggleKeyword,
                  ),
                  const SizedBox(height: 18),
                  _SyncStatus(
                    syncing: _syncingKnowledge,
                    knowledgeCount: _knowledgeCount,
                    commonDiseaseCount: _commonDiseaseCount,
                    diagnosticSymptomCount: _diagnosticSymptomCount,
                    commonDiseaseVersion: _commonDiseaseVersion,
                    onUpdate: _syncCommonDiseaseKnowledge,
                  ),
                  const SizedBox(height: 22),
                  _ResultSummary(
                    key: _resultSectionKey,
                    count: _matches.length,
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
            sliver: _matches.isEmpty
                ? SliverToBoxAdapter(
                    child: _loading
                        ? const _LoadingResult()
                        : const _EmptyResult(),
                  )
                : SliverList.separated(
                    itemBuilder: (context, index) {
                      return _MatchCard(
                        match: _matches[index],
                        diagnosticRelations: _diagnosticRelations,
                        diagnosticFeatures: _diagnosticFeatures,
                      );
                    },
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemCount: _matches.length,
                  ),
          ),
        ],
      ),
    );
  }
}

class _AppHeader extends StatelessWidget {
  const _AppHeader({this.onOpenDatabase});

  final VoidCallback? onOpenDatabase;

  @override
  Widget build(BuildContext context) {
    final strings = context.l10n;
    return Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: const Color(0xFFE0F1EB),
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Icon(Icons.health_and_safety, color: Color(0xFF2E7D6B)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                strings.brandName,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                strings.brandSubtitle,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: const Color(0xFF66736F),
                ),
              ),
            ],
          ),
        ),
        IconButton.filledTonal(
          onPressed: onOpenDatabase,
          tooltip: strings.localDatabaseTooltip,
          icon: const Icon(Icons.storage_rounded),
        ),
      ],
    );
  }
}

class _SearchPanel extends StatelessWidget {
  const _SearchPanel({
    required this.controller,
    required this.onSearch,
    required this.onChanged,
  });

  final TextEditingController controller;
  final VoidCallback onSearch;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final strings = context.l10n;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE2ECE8)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x120F2F28),
            blurRadius: 24,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              strings.describeObservation,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: controller,
              onChanged: onChanged,
              onSubmitted: (_) => onSearch(),
              minLines: 4,
              maxLines: 7,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(hintText: strings.symptomInputHint),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Text(
                    strings.medicalDisclaimer,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: const Color(0xFF73827D),
                    ),
                  ),
                ),
                FilledButton.icon(
                  onPressed: onSearch,
                  icon: const Icon(Icons.manage_search),
                  label: Text(strings.search),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _KeywordWrap extends StatelessWidget {
  const _KeywordWrap({
    required this.selectedText,
    required this.keywords,
    required this.onKeywordTap,
  });

  final String selectedText;
  final List<String> keywords;
  final ValueChanged<String> onKeywordTap;

  @override
  Widget build(BuildContext context) {
    if (keywords.isEmpty) return const SizedBox.shrink();

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final keyword in keywords)
          FilterChip(
            label: Text(keyword),
            selected: selectedText.contains(keyword),
            onSelected: (_) => onKeywordTap(keyword),
            showCheckmark: false,
            avatar: selectedText.contains(keyword)
                ? const Icon(Icons.check, size: 16)
                : null,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: const BorderSide(color: Color(0xFFD7E6E1)),
            ),
            selectedColor: const Color(0xFFDDEFE9),
            backgroundColor: Colors.white,
          ),
      ],
    );
  }
}

class _SyncStatus extends StatelessWidget {
  const _SyncStatus({
    required this.syncing,
    required this.knowledgeCount,
    required this.commonDiseaseCount,
    required this.diagnosticSymptomCount,
    required this.commonDiseaseVersion,
    required this.onUpdate,
  });

  final bool syncing;
  final int knowledgeCount;
  final int commonDiseaseCount;
  final int diagnosticSymptomCount;
  final String? commonDiseaseVersion;
  final VoidCallback onUpdate;

  @override
  Widget build(BuildContext context) {
    final strings = context.l10n;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF7F3),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFD7EAE3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.cloud_done_rounded, color: Color(0xFF2E7D6B)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  strings.localKnowledgeSynced,
                  style: Theme.of(
                    context,
                  ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 2),
                Text(
                  '当前本地保存 $knowledgeCount 条线索，其中常见病知识 $commonDiseaseCount 条。'
                  ' 诊断学症状主题 $diagnosticSymptomCount 条。'
                  '${commonDiseaseVersion == null ? '' : ' 当前版本 $commonDiseaseVersion。'}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: const Color(0xFF66736F),
                  ),
                ),
              ],
            ),
          ),
          TextButton.icon(
            onPressed: syncing ? null : onUpdate,
            icon: syncing
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.sync_rounded),
            label: Text(strings.update),
          ),
        ],
      ),
    );
  }
}

class _ResultSummary extends StatelessWidget {
  const _ResultSummary({super.key, required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final strings = context.l10n;
    return Row(
      children: [
        Text(
          strings.possibleClues,
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
          decoration: BoxDecoration(
            color: const Color(0xFFE8F1EE),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(strings.itemCount(count)),
        ),
      ],
    );
  }
}

class _MatchCard extends StatelessWidget {
  const _MatchCard({
    required this.match,
    required this.diagnosticRelations,
    required this.diagnosticFeatures,
  });

  final SymptomMatch match;
  final Map<String, List<DiagnosticRelation>> diagnosticRelations;
  final Map<String, List<DiagnosticFeature>> diagnosticFeatures;

  @override
  Widget build(BuildContext context) {
    final item = match.item;
    final relations = item.id.startsWith('diagnostic_')
        ? diagnosticRelations[item.id.replaceFirst('diagnostic_', '')] ??
              const <DiagnosticRelation>[]
        : const <DiagnosticRelation>[];
    final features = item.id.startsWith('diagnostic_')
        ? diagnosticFeatures[item.id.replaceFirst('diagnostic_', '')] ??
              const <DiagnosticFeature>[]
        : const <DiagnosticFeature>[];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE3ECE9)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: item.category.color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(item.category.icon, color: item.category.color),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${context.l10n.bodySystemLabel(item.bodySystem.name)} · ${context.l10n.conditionTypeLabel(item.conditionType.name)}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: const Color(0xFF66736F),
                      ),
                    ),
                  ],
                ),
              ),
              _UrgencyPill(level: item.urgency),
              const SizedBox(width: 8),
              _ScorePill(score: match.score),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            item.summary,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              height: 1.45,
              color: const Color(0xFF34423E),
            ),
          ),
          if (item.redFlags.isNotEmpty) ...[
            const SizedBox(height: 12),
            _InfoLine(
              icon: Icons.warning_amber_rounded,
              color: item.urgency.color,
              label: context.l10n.redFlagsLabel,
              values: item.redFlags,
            ),
          ],
          if (item.possibleCauses.isNotEmpty) ...[
            const SizedBox(height: 10),
            _InfoLine(
              icon: Icons.account_tree_outlined,
              color: const Color(0xFF2E7D6B),
              label: context.l10n.possibleCausesLabel,
              values: item.possibleCauses,
            ),
          ],
          if (item.contributorName.trim().isNotEmpty) ...[
            const SizedBox(height: 10),
            _InfoLine(
              icon: Icons.person_outline_rounded,
              color: const Color(0xFF6D5BA6),
              label: context.l10n.contributorLabel,
              values: [item.contributorName],
            ),
          ],
          if (item.referenceLinks.isNotEmpty) ...[
            const SizedBox(height: 10),
            ReferenceLinks(
              label: context.l10n.referencesLabel,
              values: item.referenceLinks,
            ),
          ],
          if (relations.isNotEmpty) ...[
            const SizedBox(height: 12),
            _DiagnosticRelations(
              item: item,
              relations: relations,
              features: features,
            ),
          ],
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final keyword in item.commonSymptoms.take(5))
                _TinyTag(
                  label: keyword,
                  highlighted: match.hitKeywords.contains(keyword),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              const Icon(
                Icons.arrow_forward_rounded,
                size: 18,
                color: Color(0xFF2E7D6B),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  item.nextStep,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: const Color(0xFF2E7D6B),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _UrgencyPill extends StatelessWidget {
  const _UrgencyPill({required this.level});

  final UrgencyLevel level;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: level.color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        context.l10n.urgencyLabel(level.name),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: level.color,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _DiagnosticRelations extends StatelessWidget {
  const _DiagnosticRelations({
    required this.item,
    required this.relations,
    required this.features,
  });

  final KnowledgeItem item;
  final List<DiagnosticRelation> relations;
  final List<DiagnosticFeature> features;

  @override
  Widget build(BuildContext context) {
    final visibleRelations = relations.take(4).toList();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF6F8FB),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE0E6F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '可能相关疾病',
            style: Theme.of(
              context,
            ).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          for (var index = 0; index < visibleRelations.length; index++) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 6),
                  child: Icon(Icons.circle, size: 6, color: Color(0xFF3377B8)),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: visibleRelations[index].conditionTitle,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        TextSpan(text: '：${visibleRelations[index].cue}'),
                      ],
                    ),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: const Color(0xFF52605C),
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
            if (index != visibleRelations.length - 1) const SizedBox(height: 6),
          ],
          if (relations.length > 4) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Text(
                    '另有 ${relations.length - 4} 条相关线索',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: const Color(0xFF66736F),
                    ),
                  ),
                ),
                TextButton.icon(
                  onPressed: () {
                    Navigator.of(context).push<void>(
                      MaterialPageRoute(
                        builder: (_) => DiagnosticRelationPage(
                          item: item,
                          relations: relations,
                          features: features,
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.chevron_right_rounded),
                  label: const Text('查看全部'),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _InfoLine extends StatelessWidget {
  const _InfoLine({
    required this.icon,
    required this.color,
    required this.label,
    required this.values,
  });

  final IconData icon;
  final Color color;
  final String label;
  final List<String> values;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            '$label：${values.take(4).join(' / ')}',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: const Color(0xFF52605C),
              height: 1.35,
            ),
          ),
        ),
      ],
    );
  }
}

class _ScorePill extends StatelessWidget {
  const _ScorePill({required this.score});

  final int score;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F7F5),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        context.l10n.matchScore(score),
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: const Color(0xFF52605C),
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _TinyTag extends StatelessWidget {
  const _TinyTag({required this.label, required this.highlighted});

  final String label;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: highlighted ? const Color(0xFFDDEFE9) : const Color(0xFFF3F6F5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: highlighted
              ? const Color(0xFF1F6F5D)
              : const Color(0xFF66736F),
          fontWeight: highlighted ? FontWeight.w800 : FontWeight.w500,
        ),
      ),
    );
  }
}

class _EmptyResult extends StatelessWidget {
  const _EmptyResult();

  @override
  Widget build(BuildContext context) {
    final strings = context.l10n;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 4),
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE3ECE9)),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.search_off_rounded,
            size: 38,
            color: Color(0xFF8DA19B),
          ),
          const SizedBox(height: 10),
          Text(
            strings.noResultTitle,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          Text(
            strings.noResultBody,
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: const Color(0xFF66736F)),
          ),
        ],
      ),
    );
  }
}

class _LoadingResult extends StatelessWidget {
  const _LoadingResult();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 4),
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE3ECE9)),
      ),
      child: const Center(child: CircularProgressIndicator()),
    );
  }
}
