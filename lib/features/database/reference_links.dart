import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class ReferenceLinks extends StatelessWidget {
  const ReferenceLinks({
    super.key,
    required this.label,
    required this.values,
    this.icon = Icons.link_rounded,
    this.color = const Color(0xFF3377B8),
    this.maxItems = 4,
  });

  final String label;
  final List<String> values;
  final IconData icon;
  final Color color;
  final int maxItems;

  @override
  Widget build(BuildContext context) {
    final visibleValues = values.where((value) => value.trim().isNotEmpty);
    final items = maxItems > 0
        ? visibleValues.take(maxItems).toList()
        : visibleValues.toList();

    if (items.isEmpty) return const SizedBox.shrink();

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 6),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$label：',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: const Color(0xFF52605C),
                  height: 1.35,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  for (final value in items) _ReferenceValue(value: value),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ReferenceValue extends StatelessWidget {
  const _ReferenceValue({required this.value});

  final String value;

  @override
  Widget build(BuildContext context) {
    final uri = _tryParseWebUri(value);
    final linkColor = Theme.of(context).colorScheme.primary;

    if (uri == null) {
      return Text(
        value,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: const Color(0xFF52605C),
          height: 1.35,
        ),
      );
    }

    return Material(
      color: linkColor.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => launchUrl(uri, mode: LaunchMode.externalApplication),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.open_in_new_rounded, size: 13, color: linkColor),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  _displayWebUri(uri),
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: linkColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Uri? _tryParseWebUri(String value) {
  final uri = Uri.tryParse(value.trim());
  if (uri == null || !uri.hasScheme || uri.host.isEmpty) return null;
  return switch (uri.scheme.toLowerCase()) {
    'http' || 'https' => uri,
    _ => null,
  };
}

String _displayWebUri(Uri uri) {
  final path = uri.path == '/' ? '' : uri.path;
  final text = '${uri.host}$path';
  if (text.length <= 36) return text;
  return '${text.substring(0, 33)}...';
}
