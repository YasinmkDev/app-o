import 'package:flutter/material.dart';

/// Widget to display custom fields from a Map.
/// 
/// Handles null/empty cases and renders custom fields as a list
/// with flexible layout for various data types.
class CustomFieldsDisplay extends StatelessWidget {
  final Map<String, dynamic>? customFields;
  final String? title;
  final EdgeInsets padding;
  final TextStyle? fieldNameStyle;
  final TextStyle? fieldValueStyle;

  const CustomFieldsDisplay({
    Key? key,
    this.customFields,
    this.title = 'Custom Fields',
    this.padding = const EdgeInsets.all(16),
    this.fieldNameStyle,
    this.fieldValueStyle,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (customFields == null || customFields!.isEmpty) {
      return const SizedBox.shrink();
    }

    final fields = customFields!.entries.toList();

    return Padding(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null && title!.isNotEmpty) ...[
            Text(
              title!,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
          ],
          ...fields.asMap().entries.map((entry) {
            final index = entry.key;
            final field = entry.value;
            final fieldName = field.key;
            final fieldValue = field.value;

            return _buildFieldRow(
              context,
              fieldName,
              fieldValue,
              isLast: index == fields.length - 1,
            );
          }),
        ],
      ),
    );
  }

  Widget _buildFieldRow(
    BuildContext context,
    String fieldName,
    dynamic fieldValue, {
    required bool isLast,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _formatFieldName(fieldName),
            style: fieldNameStyle ??
                Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: Colors.grey.shade600,
                      fontSize: 12,
                    ),
          ),
          const SizedBox(height: 4),
          _buildFieldValue(context, fieldValue),
          if (!isLast) Divider(color: Colors.grey.shade300),
        ],
      ),
    );
  }

  Widget _buildFieldValue(BuildContext context, dynamic fieldValue) {
    if (fieldValue == null) {
      return Text(
        '—',
        style: fieldValueStyle ??
            Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey.shade500,
                  fontStyle: FontStyle.italic,
                ),
      );
    }

    if (fieldValue is Map || fieldValue is List) {
      return _buildComplexValue(context, fieldValue);
    }

    return Text(
      _formatValue(fieldValue),
      style: fieldValueStyle ?? Theme.of(context).textTheme.bodyMedium,
      maxLines: 3,
      overflow: TextOverflow.ellipsis,
    );
  }

  Widget _buildComplexValue(BuildContext context, dynamic value) {
    final displayText = value is Map
        ? '{${value.length} items}'
        : value is List
            ? '[${value.length} items]'
            : '—';

    return Tooltip(
      message: value.toString(),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Text(
          displayText,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.grey.shade700,
                fontFamily: 'monospace',
              ),
        ),
      ),
    );
  }

  String _formatFieldName(String name) {
    // Convert snake_case or camelCase to Title Case
    return name
        .replaceAllMapped(
          RegExp(r'([a-z])([A-Z])'),
          (match) => '${match.group(1)} ${match.group(2)}',
        )
        .replaceAll('_', ' ')
        .split(' ')
        .map((word) => word.isEmpty ? '' : word[0].toUpperCase() + word.substring(1))
        .join(' ');
  }

  String _formatValue(dynamic value) {
    if (value is bool) {
      return value ? 'Yes' : 'No';
    }
    if (value is double) {
      return value.toStringAsFixed(2);
    }
    if (value is DateTime) {
      return value.toString().split('.')[0];
    }
    return value.toString();
  }
}

/// Compact version of custom fields display (horizontal layout).
class CustomFieldsDisplayCompact extends StatelessWidget {
  final Map<String, dynamic>? customFields;
  final int maxFields;
  final EdgeInsets padding;

  const CustomFieldsDisplayCompact({
    Key? key,
    this.customFields,
    this.maxFields = 5,
    this.padding = const EdgeInsets.all(8),
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (customFields == null || customFields!.isEmpty) {
      return const SizedBox.shrink();
    }

    final fields = customFields!.entries.take(maxFields).toList();
    final hasMore = (customFields?.length ?? 0) > maxFields;

    return Padding(
      padding: padding,
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          ...fields.map((entry) {
            return Chip(
              label: Text(
                '${_formatFieldName(entry.key)}: ${_formatValue(entry.value)}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12),
              ),
              visualDensity: VisualDensity.compact,
            );
          }),
          if (hasMore)
            Chip(
              label: Text(
                '+${(customFields?.length ?? 0) - maxFields} more',
                style: const TextStyle(fontSize: 12),
              ),
              visualDensity: VisualDensity.compact,
            ),
        ],
      ),
    );
  }

  String _formatFieldName(String name) {
    return name
        .replaceAllMapped(
          RegExp(r'([a-z])([A-Z])'),
          (match) => '${match.group(1)} ${match.group(2)}',
        )
        .replaceAll('_', ' ')
        .split(' ')
        .map((word) => word.isEmpty ? '' : word[0].toUpperCase() + word.substring(1))
        .join(' ');
  }

  String _formatValue(dynamic value) {
    if (value is bool) return value ? 'Yes' : 'No';
    if (value is double) return value.toStringAsFixed(2);
    if (value is Map || value is List) return '...';
    return value.toString();
  }
}
