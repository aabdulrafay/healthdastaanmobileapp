import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:healthdastaan/core/config/app_config.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';

/// Profile placeholder tab.
class ProfileTabScreen extends ConsumerWidget {
  const ProfileTabScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final config = ref.watch(appConfigProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.tabProfile),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: CircleAvatar(
              radius: 40,
              backgroundColor: Theme.of(context).colorScheme.primaryContainer,
              child: const Icon(
                Icons.person,
                size: 44,
                color: Color(0xFF006A71),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Center(
            child: Text(
              l10n.tabProfile,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: Text(
              l10n.placeholderScreenContent,
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 24),
          Card(
            child: ListTile(
              leading: const Icon(Icons.monitor_heart_outlined, color: Color(0xFF006A71)),
              title: Text(l10n.systemStatusTitle),
              subtitle: Text('${config.environment.displayName} • ${config.apiBaseUrl}'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/status'),
            ),
          ),
        ],
      ),
    );
  }
}
