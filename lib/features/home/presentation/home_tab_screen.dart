import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:healthdastaan/core/config/app_config.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';

/// Home tab placeholder screen providing system overview and status navigation.
class HomeTabScreen extends ConsumerWidget {
  const HomeTabScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final config = ref.watch(appConfigProvider);
    final currentLocale = ref.watch(localeProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appTitle),
        actions: [
          PopupMenuButton<AppLanguage>(
            tooltip: l10n.languageLabel,
            icon: const Icon(Icons.language),
            initialValue: AppLanguage.fromLocale(currentLocale),
            onSelected: (language) {
              ref.read(localeProvider.notifier).language = language;
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: AppLanguage.english,
                child: Text(l10n.english),
              ),
              PopupMenuItem(
                value: AppLanguage.urdu,
                child: Text(l10n.urdu),
              ),
              PopupMenuItem(
                value: AppLanguage.romanUrdu,
                child: Text(l10n.romanUrdu),
              ),
            ],
          ),
          IconButton(
            tooltip: l10n.systemStatusTitle,
            icon: const Icon(Icons.monitor_heart_outlined),
            onPressed: () => context.push('/status'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Welcome greeting banner
          Card(
            color: Theme.of(context).colorScheme.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.health_and_safety_rounded,
                        size: 32,
                        color: Theme.of(context).colorScheme.onPrimaryContainer,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          l10n.appTitle,
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                color: Theme.of(context).colorScheme.onPrimaryContainer,
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l10n.placeholderScreenContent,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onPrimaryContainer,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Connectivity & Status verification card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surfaceContainer,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.hub_rounded, color: Color(0xFF006A71)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.systemStatusTitle,
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                            Text(
                              '${config.environment.displayName} • ${config.apiBaseUrl}',
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: Theme.of(context).colorScheme.outline,
                                  ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () => context.push('/status'),
                    icon: const Icon(Icons.arrow_forward_rounded),
                    label: Text(l10n.systemStatusTitle),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Language Switcher Demonstration
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.languageLabel,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  const SizedBox(height: 12),
                  SegmentedButton<AppLanguage>(
                    segments: [
                      ButtonSegment(
                        value: AppLanguage.english,
                        label: Text(l10n.english),
                      ),
                      ButtonSegment(
                        value: AppLanguage.urdu,
                        label: Text(l10n.urdu),
                      ),
                      ButtonSegment(
                        value: AppLanguage.romanUrdu,
                        label: Text(l10n.romanUrdu),
                      ),
                    ],
                    selected: {AppLanguage.fromLocale(currentLocale)},
                    onSelectionChanged: (selectedSet) {
                      ref.read(localeProvider.notifier).language = selectedSet.first;
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
