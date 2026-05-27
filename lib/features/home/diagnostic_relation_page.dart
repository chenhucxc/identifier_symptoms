import 'package:flutter/material.dart';
import 'package:identifier_symptoms/features/database/symptom_knowledge_base.dart';

class DiagnosticRelationPage extends StatelessWidget {
  const DiagnosticRelationPage({
    super.key,
    required this.item,
    required this.relations,
    required this.features,
  });

  final KnowledgeItem item;
  final List<DiagnosticRelation> relations;
  final List<DiagnosticFeature> features;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(item.title)),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              sliver: SliverToBoxAdapter(
                child: _SymptomSummary(
                  item: item,
                  relationCount: relations.length,
                ),
              ),
            ),
            if (features.isNotEmpty)
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                sliver: SliverToBoxAdapter(
                  child: _FeaturePanel(features: features),
                ),
              ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
              sliver: SliverList.separated(
                itemBuilder: (context, index) {
                  return _RelationTile(
                    index: index + 1,
                    relation: relations[index],
                  );
                },
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemCount: relations.length,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FeaturePanel extends StatelessWidget {
  const _FeaturePanel({required this.features});

  final List<DiagnosticFeature> features;

  @override
  Widget build(BuildContext context) {
    final grouped = <String, List<DiagnosticFeature>>{};
    for (final feature in features) {
      grouped.putIfAbsent(feature.dimension, () => []).add(feature);
    }
    final dimensions = grouped.entries.toList();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF6F8FB),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE0E6F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '表现特征',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          for (
            var dimensionIndex = 0;
            dimensionIndex < dimensions.length;
            dimensionIndex++
          ) ...[
            Text(
              dimensions[dimensionIndex].key,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: const Color(0xFF52605C),
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            for (
              var featureIndex = 0;
              featureIndex < dimensions[dimensionIndex].value.length;
              featureIndex++
            ) ...[
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text:
                          dimensions[dimensionIndex].value[featureIndex].label,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    TextSpan(
                      text:
                          '：${dimensions[dimensionIndex].value[featureIndex].cue}',
                    ),
                  ],
                ),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: const Color(0xFF52605C),
                  height: 1.45,
                ),
              ),
              if (featureIndex != dimensions[dimensionIndex].value.length - 1)
                const SizedBox(height: 6),
            ],
            if (dimensionIndex != dimensions.length - 1)
              const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}

class _SymptomSummary extends StatelessWidget {
  const _SymptomSummary({required this.item, required this.relationCount});

  final KnowledgeItem item;
  final int relationCount;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE3ECE9)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            item.title,
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          Text(
            item.summary,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: const Color(0xFF34423E),
              height: 1.45,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFEFF7F3),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '共整理 $relationCount 条相关疾病线索',
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: const Color(0xFF2E7D6B),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RelationTile extends StatelessWidget {
  const _RelationTile({required this.index, required this.relation});

  final int index;
  final DiagnosticRelation relation;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE3ECE9)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 28,
            height: 28,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(0xFFEAF1F8),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              '$index',
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: const Color(0xFF3377B8),
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  relation.conditionTitle,
                  style: Theme.of(
                    context,
                  ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                Text(
                  relation.cue,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: const Color(0xFF66736F),
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
