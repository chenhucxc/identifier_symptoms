import 'package:flutter/material.dart';
import 'package:identifier_symptoms/features/database/reference_links.dart';
import 'package:identifier_symptoms/features/database/symptom_file_transfer.dart';
import 'package:identifier_symptoms/features/database/symptom_knowledge_base.dart';
import 'package:identifier_symptoms/l10n/localization_extensions.dart';

class DatabasePage extends StatefulWidget {
  const DatabasePage({super.key, this.refreshRevision = 0});

  final int refreshRevision;

  @override
  State<DatabasePage> createState() => _DatabasePageState();
}

class _DatabasePageState extends State<DatabasePage> {
  static const _pageSize = 20;

  final SymptomDatabaseRepository _repository =
      SymptomDatabaseRepository.instance;
  late final SymptomFileTransfer _fileTransfer = SymptomFileTransfer(
    repository: _repository,
  );
  final List<KnowledgeItem> _items = [];
  SymptomCategory? _selectedCategory;
  bool _loading = true;
  bool _loadingMore = false;
  bool _hasMore = true;
  int _totalCount = 0;

  @override
  void didUpdateWidget(covariant DatabasePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshRevision != widget.refreshRevision) {
      _reload();
    }
  }

  void _reload() {
    setState(() {
      _items.clear();
      _loading = true;
      _hasMore = true;
    });
    _loadFirstPage();
  }

  @override
  void initState() {
    super.initState();
    _loadFirstPage();
  }

  Future<void> _loadFirstPage() async {
    final category = _selectedCategory;
    final total = await _repository.countByCategory(category);
    final items = await _repository.pagedItems(
      category: category,
      limit: _pageSize,
      offset: 0,
    );
    if (!mounted || category != _selectedCategory) return;
    setState(() {
      _items
        ..clear()
        ..addAll(items);
      _totalCount = total;
      _hasMore = items.length < total;
      _loading = false;
      _loadingMore = false;
    });
  }

  Future<void> _loadMore() async {
    if (_loading || _loadingMore || !_hasMore) return;
    setState(() {
      _loadingMore = true;
    });

    final category = _selectedCategory;
    final items = await _repository.pagedItems(
      category: category,
      limit: _pageSize,
      offset: _items.length,
    );
    if (!mounted || category != _selectedCategory) return;
    setState(() {
      _items.addAll(items);
      _hasMore = _items.length < _totalCount;
      _loadingMore = false;
    });
  }

  void _selectCategory(SymptomCategory? category) {
    if (_selectedCategory == category) return;
    setState(() {
      _selectedCategory = category;
      _items.clear();
      _loading = true;
      _hasMore = true;
      _loadingMore = false;
    });
    _loadFirstPage();
  }

  Future<void> _importFile() async {
    try {
      final count = await _fileTransfer.pickAndImportJsonFile();
      if (!mounted || count == null) return;
      _reload();
      _showMessage(context.l10n.importedCount(count));
    } on Object catch (error) {
      if (!mounted) return;
      _showMessage(context.l10n.importFailed(error));
    }
  }

  Future<void> _shareExport() async {
    try {
      await _fileTransfer.shareExport(
        userOnly: false,
        shareText: context.l10n.exportShareFileText,
      );
      if (!mounted) return;
      _showMessage(context.l10n.exportShareOpened);
    } on Object catch (error) {
      if (!mounted) return;
      _showMessage(context.l10n.exportFailed(error));
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.l10n;
    return SafeArea(
      child: CustomScrollView(
        slivers: [
          SliverAppBar(
            title: Text(strings.database),
            floating: true,
            actions: [
              IconButton(
                onPressed: _importFile,
                tooltip: strings.importFile,
                icon: const Icon(Icons.file_open_rounded),
              ),
              IconButton(
                onPressed: _shareExport,
                tooltip: strings.exportShare,
                icon: const Icon(Icons.ios_share_rounded),
              ),
              IconButton(
                onPressed: _reload,
                tooltip: strings.refresh,
                icon: const Icon(Icons.refresh_rounded),
              ),
            ],
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
            sliver: SliverToBoxAdapter(
              child: _DatabaseStatusCard(
                itemCount: _totalCount,
                loadedCount: _items.length,
                loading: _loading,
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: _CategoryFilterBar(
              selectedCategory: _selectedCategory,
              onSelected: _selectCategory,
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 14)),
          if (_loading)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_items.isEmpty)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: Center(child: Text('暂无该分类条目')),
            )
          else ...[
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              sliver: SliverList.separated(
                itemBuilder: (context, index) {
                  final item = _items[index];
                  return _KnowledgeListTile(item: item);
                },
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemCount: _items.length,
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
              sliver: SliverToBoxAdapter(
                child: _LoadMoreButton(
                  hasMore: _hasMore,
                  loading: _loadingMore,
                  loadedCount: _items.length,
                  totalCount: _totalCount,
                  onPressed: _loadMore,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DatabaseStatusCard extends StatelessWidget {
  const _DatabaseStatusCard({
    required this.itemCount,
    required this.loadedCount,
    required this.loading,
  });

  final int itemCount;
  final int loadedCount;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final strings = context.l10n;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF7F3),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFD7EAE3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.cloud_done_rounded, color: Color(0xFF2E7D6B)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  loading
                      ? strings.readingLocalDatabase
                      : strings.sqliteLocalDatabase,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  loading
                      ? strings.openingLocalDatabase
                      : '${strings.databaseSummary(itemCount)} 已加载 $loadedCount 条。',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: const Color(0xFF66736F),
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

class _CategoryFilterBar extends StatelessWidget {
  const _CategoryFilterBar({
    required this.selectedCategory,
    required this.onSelected,
  });

  final SymptomCategory? selectedCategory;
  final ValueChanged<SymptomCategory?> onSelected;

  @override
  Widget build(BuildContext context) {
    final chips = <Widget>[
      FilterChip(
        label: const Text('全部'),
        selected: selectedCategory == null,
        onSelected: (_) => onSelected(null),
        showCheckmark: false,
      ),
      for (final category in SymptomCategory.values)
        FilterChip(
          avatar: Icon(category.icon, size: 16, color: category.color),
          label: Text(context.l10n.categoryLabel(category.name)),
          selected: selectedCategory == category,
          onSelected: (_) => onSelected(category),
          showCheckmark: false,
        ),
    ];

    return SizedBox(
      height: 42,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        scrollDirection: Axis.horizontal,
        itemBuilder: (_, index) => chips[index],
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemCount: chips.length,
      ),
    );
  }
}

class _LoadMoreButton extends StatelessWidget {
  const _LoadMoreButton({
    required this.hasMore,
    required this.loading,
    required this.loadedCount,
    required this.totalCount,
    required this.onPressed,
  });

  final bool hasMore;
  final bool loading;
  final int loadedCount;
  final int totalCount;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final label = hasMore ? '加载更多' : '已显示全部 $loadedCount 条';

    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: hasMore && !loading ? onPressed : null,
        icon: loading
            ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Icon(hasMore ? Icons.expand_more_rounded : Icons.done_rounded),
        label: Text(
          loading ? '正在加载...' : '$label / 共 $totalCount 条',
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }
}

class _KnowledgeListTile extends StatelessWidget {
  const _KnowledgeListTile({required this.item});

  final KnowledgeItem item;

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
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: item.category.color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(item.category.icon, color: item.category.color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.title,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    _SourcePill(source: item.source),
                  ],
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    _MiniPill(
                      label: context.l10n.urgencyLabel(item.urgency.name),
                      color: item.urgency.color,
                    ),
                    _MiniPill(
                      label: context.l10n.bodySystemLabel(item.bodySystem.name),
                      color: const Color(0xFF3377B8),
                    ),
                    _MiniPill(
                      label: context.l10n.conditionTypeLabel(
                        item.conditionType.name,
                      ),
                      color: const Color(0xFF6D5BA6),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  item.summary,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: const Color(0xFF66736F),
                  ),
                ),
                if (item.contributorName.trim().isNotEmpty ||
                    item.referenceLinks.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  if (item.contributorName.trim().isNotEmpty)
                    Text(
                      '${context.l10n.contributorLabel}: ${item.contributorName}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: const Color(0xFF66736F),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  if (item.referenceLinks.isNotEmpty) ...[
                    if (item.contributorName.trim().isNotEmpty)
                      const SizedBox(height: 6),
                    ReferenceLinks(
                      label: context.l10n.referencesLabel,
                      values: item.referenceLinks,
                      maxItems: 2,
                    ),
                  ],
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniPill extends StatelessWidget {
  const _MiniPill({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: color,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _SourcePill extends StatelessWidget {
  const _SourcePill({required this.source});

  final KnowledgeSource source;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(left: 8),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F7F5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        context.l10n.sourceLabel(source.name),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: const Color(0xFF52605C),
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
