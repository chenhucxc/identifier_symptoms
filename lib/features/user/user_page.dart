import 'package:flutter/material.dart';
import 'package:identifier_symptoms/features/database/symptom_knowledge_base.dart';
import 'package:identifier_symptoms/l10n/localization_extensions.dart';

class UserPage extends StatefulWidget {
  const UserPage({
    super.key,
    this.refreshRevision = 0,
    this.onKnowledgeUpdated,
  });

  final int refreshRevision;
  final VoidCallback? onKnowledgeUpdated;

  @override
  State<UserPage> createState() => _UserPageState();
}

class _UserPageState extends State<UserPage> {
  final SymptomDatabaseRepository _repository =
      SymptomDatabaseRepository.instance;
  late Future<_UserStats> _statsFuture = _loadStats();

  @override
  void didUpdateWidget(covariant UserPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshRevision != widget.refreshRevision) {
      _reload();
    }
  }

  void _reload() {
    setState(() {
      _statsFuture = _loadStats();
    });
  }

  Future<_UserStats> _loadStats() async {
    final results = await Future.wait<int>([
      _repository.count(),
      _repository.countBySource(KnowledgeSource.user),
      _repository.countBySource(KnowledgeSource.builtIn),
      _repository.countBySource(KnowledgeSource.imported),
      _repository.countCommonDiseaseKnowledge(),
    ]);

    return _UserStats(
      totalKnowledge: results[0],
      userUploads: results[1],
      builtInItems: results[2],
      importedItems: results[3],
      commonDiseaseItems: results[4],
    );
  }

  Future<void> _showSyncHistory() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => _LocalKnowledgeSyncHistoryPage(
          repository: _repository,
          onCommonRollbackCompleted: (record, count) {
            _reload();
            widget.onKnowledgeUpdated?.call();
            if (!mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('已回退到 ${record.version}，恢复 $count 条常见病知识'),
              ),
            );
          },
          onDiagnosticRollbackCompleted: (record, count) {
            _reload();
            widget.onKnowledgeUpdated?.call();
            if (!mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('已回退到 ${record.version}，恢复 $count 条诊断学症状主题'),
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.l10n;
    return SafeArea(
      child: FutureBuilder<_UserStats>(
        future: _statsFuture,
        builder: (context, snapshot) {
          final stats = snapshot.data ?? _UserStats.empty;
          final loading = snapshot.connectionState != ConnectionState.done;

          return CustomScrollView(
            slivers: [
              SliverAppBar(
                title: Text(strings.profile),
                floating: true,
                actions: [
                  IconButton(
                    onPressed: _reload,
                    tooltip: strings.refresh,
                    icon: const Icon(Icons.refresh_rounded),
                  ),
                ],
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                sliver: SliverList.list(
                  children: [
                    _ProfileCard(stats: stats, loading: loading),
                    const SizedBox(height: 14),
                    _UserStatRow(stats: stats, loading: loading),
                    const SizedBox(height: 14),
                    _SettingTile(
                      icon: Icons.storage_rounded,
                      title: '本地知识库',
                      subtitle: loading
                          ? '正在读取本机数据库'
                          : '共 ${stats.totalKnowledge} 条，内置 ${stats.builtInItems} 条，导入 ${stats.importedItems} 条',
                      onTap: _showSyncHistory,
                    ),
                    _SettingTile(
                      icon: Icons.edit_note_rounded,
                      title: strings.myUploads,
                      subtitle: '${stats.userUploads} 条由你保存到本地的知识',
                      onTap: () {},
                    ),
                    _SettingTile(
                      icon: Icons.manage_search_rounded,
                      title: strings.searchHistory,
                      subtitle: '当前版本仅即时检索，暂未保存历史记录',
                      onTap: () {},
                    ),
                    _SettingTile(
                      icon: Icons.privacy_tip_outlined,
                      title: strings.privacyAndData,
                      subtitle: '知识库和上传内容保存在本机 SQLite 数据库中',
                      onTap: () {},
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _UserStats {
  const _UserStats({
    required this.totalKnowledge,
    required this.userUploads,
    required this.builtInItems,
    required this.importedItems,
    required this.commonDiseaseItems,
  });

  static const empty = _UserStats(
    totalKnowledge: 0,
    userUploads: 0,
    builtInItems: 0,
    importedItems: 0,
    commonDiseaseItems: 0,
  );

  final int totalKnowledge;
  final int userUploads;
  final int builtInItems;
  final int importedItems;
  final int commonDiseaseItems;
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({required this.stats, required this.loading});

  final _UserStats stats;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final strings = context.l10n;
    final subtitle = loading
        ? '正在整理本地数据...'
        : '本机已保存 ${stats.totalKnowledge} 条线索，常见病知识 ${stats.commonDiseaseItems} 条。';

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE3ECE9)),
      ),
      child: Row(
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: const Color(0xFFE0F1EB),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Icon(Icons.person, color: Color(0xFF2E7D6B)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  strings.localUser,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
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

class _UserStatRow extends StatelessWidget {
  const _UserStatRow({required this.stats, required this.loading});

  final _UserStats stats;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final placeholder = loading ? '-' : null;
    return Row(
      children: [
        Expanded(
          child: _StatCard(
            value: placeholder ?? stats.totalKnowledge.toString(),
            label: '线索',
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _StatCard(
            value: placeholder ?? stats.userUploads.toString(),
            label: '我的上传',
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _StatCard(
            value: placeholder ?? stats.commonDiseaseItems.toString(),
            label: '常见病',
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE3ECE9)),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: const Color(0xFF66736F)),
          ),
        ],
      ),
    );
  }
}

class _SettingTile extends StatelessWidget {
  const _SettingTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE3ECE9)),
      ),
      child: ListTile(
        leading: Icon(icon, color: const Color(0xFF2E7D6B)),
        title: Text(title),
        subtitle: Text(subtitle, maxLines: 2, overflow: TextOverflow.ellipsis),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: onTap,
      ),
    );
  }
}

class _LocalKnowledgeSyncHistoryPage extends StatefulWidget {
  const _LocalKnowledgeSyncHistoryPage({
    required this.repository,
    required this.onCommonRollbackCompleted,
    required this.onDiagnosticRollbackCompleted,
  });

  final SymptomDatabaseRepository repository;
  final void Function(CommonDiseaseSyncRecord record, int count)
  onCommonRollbackCompleted;
  final void Function(DiagnosticSymptomSyncRecord record, int count)
  onDiagnosticRollbackCompleted;

  @override
  State<_LocalKnowledgeSyncHistoryPage> createState() =>
      _LocalKnowledgeSyncHistoryPageState();
}

class _LocalKnowledgeSyncHistoryPageState
    extends State<_LocalKnowledgeSyncHistoryPage> {
  late Future<_SyncHistoryPayload> _recordsFuture = _loadRecords();
  String? _rollingBackKey;

  Future<_SyncHistoryPayload> _loadRecords() async {
    final results = await Future.wait<Object?>([
      widget.repository.commonDiseaseSyncHistory(),
      widget.repository.diagnosticSymptomSyncHistory(),
    ]);
    return _SyncHistoryPayload(
      commonRecords: results[0] as List<CommonDiseaseSyncRecord>,
      diagnosticRecords: results[1] as List<DiagnosticSymptomSyncRecord>,
    );
  }

  void _reload() {
    setState(() {
      _recordsFuture = _loadRecords();
    });
  }

  Future<void> _rollback(CommonDiseaseSyncRecord record) async {
    setState(() {
      _rollingBackKey = 'common_${record.id}';
    });
    try {
      final count = await widget.repository.rollbackCommonDiseaseKnowledge(
        record.id,
      );
      widget.onCommonRollbackCompleted(record, count);
      _reload();
    } on Object catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('回退失败：$error')));
    } finally {
      if (mounted) {
        setState(() {
          _rollingBackKey = null;
        });
      }
    }
  }

  Future<void> _rollbackDiagnostic(DiagnosticSymptomSyncRecord record) async {
    setState(() {
      _rollingBackKey = 'diagnostic_${record.id}';
    });
    try {
      final count = await widget.repository.rollbackDiagnosticSymptomKnowledge(
        record.id,
      );
      widget.onDiagnosticRollbackCompleted(record, count);
      _reload();
    } on Object catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('回退失败：$error')));
    } finally {
      if (mounted) {
        setState(() {
          _rollingBackKey = null;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('本地知识库记录'),
        actions: [
          IconButton(
            onPressed: _reload,
            tooltip: '刷新',
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: FutureBuilder<_SyncHistoryPayload>(
        future: _recordsFuture,
        builder: (context, snapshot) {
          final payload = snapshot.data ?? _SyncHistoryPayload.empty;
          final loading = snapshot.connectionState != ConnectionState.done;

          if (loading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (payload.commonRecords.isEmpty &&
              payload.diagnosticRecords.isEmpty) {
            return const Center(child: Text('还没有同步记录'));
          }

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            children: [
              _SyncHistorySection<CommonDiseaseSyncRecord>(
                title: '常见病知识',
                records: payload.commonRecords,
                rollingBackKey: _rollingBackKey,
                recordKey: (record) => 'common_${record.id}',
                versionOf: (record) => record.version,
                itemCountOf: (record) => record.itemCount,
                syncedAtOf: (record) => record.syncedAt,
                isCurrentOf: (record) => record.isCurrent,
                onRollback: _rollback,
              ),
              const SizedBox(height: 18),
              _SyncHistorySection<DiagnosticSymptomSyncRecord>(
                title: '诊断学症状主题',
                records: payload.diagnosticRecords,
                rollingBackKey: _rollingBackKey,
                recordKey: (record) => 'diagnostic_${record.id}',
                versionOf: (record) => record.version,
                itemCountOf: (record) => record.itemCount,
                syncedAtOf: (record) => record.syncedAt,
                isCurrentOf: (record) => record.isCurrent,
                onRollback: _rollbackDiagnostic,
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SyncHistoryPayload {
  const _SyncHistoryPayload({
    required this.commonRecords,
    required this.diagnosticRecords,
  });

  static const empty = _SyncHistoryPayload(
    commonRecords: [],
    diagnosticRecords: [],
  );

  final List<CommonDiseaseSyncRecord> commonRecords;
  final List<DiagnosticSymptomSyncRecord> diagnosticRecords;
}

class _SyncHistorySection<T> extends StatelessWidget {
  const _SyncHistorySection({
    required this.title,
    required this.records,
    required this.rollingBackKey,
    required this.recordKey,
    required this.versionOf,
    required this.itemCountOf,
    required this.syncedAtOf,
    required this.isCurrentOf,
    required this.onRollback,
  });

  final String title;
  final List<T> records;
  final String? rollingBackKey;
  final String Function(T record) recordKey;
  final String Function(T record) versionOf;
  final int Function(T record) itemCountOf;
  final DateTime Function(T record) syncedAtOf;
  final bool Function(T record) isCurrentOf;
  final Future<void> Function(T record) onRollback;

  @override
  Widget build(BuildContext context) {
    final currentRecords = records.where(isCurrentOf).toList();
    final historyRecords = records
        .where((record) => !isCurrentOf(record))
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 10),
        if (records.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFE3ECE9)),
            ),
            child: const Text('还没有同步记录'),
          )
        else ...[
          if (currentRecords.isNotEmpty) ...[
            Text(
              '当前使用',
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: const Color(0xFF2E7D6B),
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            _SyncHistoryTile<T>(
              record: currentRecords.first,
              rollingBack: false,
              versionOf: versionOf,
              itemCountOf: itemCountOf,
              syncedAtOf: syncedAtOf,
              isCurrentOf: isCurrentOf,
              onRollback: onRollback,
            ),
          ],
          if (historyRecords.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(
              '历史版本',
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: const Color(0xFF66736F),
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            for (var index = 0; index < historyRecords.length; index++) ...[
              _SyncHistoryTile<T>(
                record: historyRecords[index],
                rollingBack: rollingBackKey == recordKey(historyRecords[index]),
                versionOf: versionOf,
                itemCountOf: itemCountOf,
                syncedAtOf: syncedAtOf,
                isCurrentOf: isCurrentOf,
                onRollback: onRollback,
              ),
              if (index != historyRecords.length - 1)
                const SizedBox(height: 10),
            ],
          ],
        ],
      ],
    );
  }
}

class _SyncHistoryTile<T> extends StatelessWidget {
  const _SyncHistoryTile({
    required this.record,
    required this.rollingBack,
    required this.versionOf,
    required this.itemCountOf,
    required this.syncedAtOf,
    required this.isCurrentOf,
    required this.onRollback,
  });

  final T record;
  final bool rollingBack;
  final String Function(T record) versionOf;
  final int Function(T record) itemCountOf;
  final DateTime Function(T record) syncedAtOf;
  final bool Function(T record) isCurrentOf;
  final Future<void> Function(T record) onRollback;

  @override
  Widget build(BuildContext context) {
    final current = isCurrentOf(record);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: current ? const Color(0xFFEFF7F3) : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: current ? const Color(0xFFBFE1D6) : const Color(0xFFE3ECE9),
        ),
      ),
      child: Row(
        children: [
          Icon(
            current ? Icons.check_circle_rounded : Icons.history_rounded,
            color: current ? const Color(0xFF2E7D6B) : const Color(0xFF66736F),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '版本 ${versionOf(record)}',
                  style: Theme.of(
                    context,
                  ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                Text(
                  '${itemCountOf(record)} 条知识条目 · ${_formatSyncTime(syncedAtOf(record))}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: const Color(0xFF66736F),
                  ),
                ),
              ],
            ),
          ),
          if (current)
            Text(
              '当前使用中',
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: const Color(0xFF2E7D6B),
                fontWeight: FontWeight.w800,
              ),
            )
          else
            TextButton(
              onPressed: rollingBack ? null : () => onRollback(record),
              child: rollingBack
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('回退'),
            ),
        ],
      ),
    );
  }
}

String _formatSyncTime(DateTime value) {
  String two(int number) => number.toString().padLeft(2, '0');
  return '${value.year}-${two(value.month)}-${two(value.day)} '
      '${two(value.hour)}:${two(value.minute)}';
}
