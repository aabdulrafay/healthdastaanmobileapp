import 'package:flutter/material.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';

/// Book of Life placeholder tab.
class BookOfLifeTabScreen extends StatelessWidget {
  const BookOfLifeTabScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.tabBookOfLife),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.auto_stories_outlined,
                size: 64,
                color: Color(0xFF006A71),
              ),
              const SizedBox(height: 16),
              Text(
                l10n.tabBookOfLife,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(
                l10n.placeholderScreenContent,
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
