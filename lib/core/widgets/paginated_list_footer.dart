import 'package:flutter/material.dart';
import 'package:healthdastaan/app/theme/design_tokens.dart';

/// Shared footer for paginated mobile lists: bottom loader, "Load more" button, or end-of-list message.
class PaginatedListFooter extends StatelessWidget {
  const PaginatedListFooter({
    required this.hasMore,
    required this.isLoadingMore,
    required this.onLoadMore,
    this.itemCount = 0,
    super.key,
  });

  final bool hasMore;
  final bool isLoadingMore;
  final VoidCallback onLoadMore;
  final int itemCount;

  @override
  Widget build(BuildContext context) {
    final isUr = Localizations.localeOf(context).languageCode == 'ur';
    final theme = Theme.of(context);

    if (isLoadingMore) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: DesignTokens.space16),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (hasMore) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: DesignTokens.space12),
        child: Center(
          child: OutlinedButton.icon(
            onPressed: onLoadMore,
            icon: const Icon(Icons.expand_more_rounded),
            label: Text(isUr ? 'مزید لوڈ کریں' : 'Load more'),
          ),
        ),
      );
    }

    if (itemCount == 0) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: DesignTokens.space16),
      child: Center(
        child: Text(
          isUr ? 'تمام ریکارڈز دکھا دیے گئے ہیں' : 'End of list',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
