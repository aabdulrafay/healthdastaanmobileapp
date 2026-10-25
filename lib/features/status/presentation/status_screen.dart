import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:healthdastaan/core/config/app_config.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';
import 'package:healthdastaan/features/status/application/health_controller.dart';
import 'package:healthdastaan/features/status/domain/health_status.dart';

/// Screen displaying backend REST API, database, and AI service connectivity.
/// Fully localized, RTL-aware, and decoupled from any direct network calls.
class StatusScreen extends ConsumerWidget {
  const StatusScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final healthAsync = ref.watch(healthControllerProvider);
    final config = ref.watch(appConfigProvider);
    final currentLocale = ref.watch(localeProvider);
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.systemStatusTitle),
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
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(healthControllerProvider.notifier).refresh(),
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // Environment info card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          l10n.environmentLabel,
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                color: Theme.of(context).colorScheme.outline,
                              ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.primaryContainer,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            config.environment.displayName,
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.onPrimaryContainer,
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.apiBaseUrlLabel,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.outline,
                          ),
                    ),
                    const SizedBox(height: 2),
                    SelectableText(
                      config.apiBaseUrl,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Services Status Title
            Text(
              l10n.systemStatusSubtitle,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 12),

            // Health async state handler
            healthAsync.when(
              loading: () => Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 40),
                  child: Column(
                    children: [
                      const CircularProgressIndicator(),
                      const SizedBox(height: 16),
                      Text(l10n.checkingStatus),
                    ],
                  ),
                ),
              ),
              error: (err, stack) => _buildErrorCard(context, ref, err.toString()),
              data: (health) => _buildStatusList(context, health),
            ),

            const SizedBox(height: 24),

            // Manual refresh button
            ElevatedButton.icon(
              onPressed: () => ref.read(healthControllerProvider.notifier).refresh(),
              icon: const Icon(Icons.refresh_rounded),
              label: Text(l10n.refreshStatus),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusList(BuildContext context, HealthStatus health) {
    final l10n = context.l10n;

    return Column(
      children: [
        _ServiceStatusCard(
          title: l10n.backendService,
          subtitle: 'NestJS REST Core (/v1)',
          icon: Icons.dns_rounded,
          isHealthy: health.isBackendOk,
          statusLabel: health.isBackendOk ? l10n.statusOperational : l10n.statusDown,
        ),
        const SizedBox(height: 12),
        _ServiceStatusCard(
          title: l10n.databaseService,
          subtitle: 'Relational Health Data Storage',
          icon: Icons.storage_rounded,
          isHealthy: health.isDatabaseOk,
          statusLabel: health.isDatabaseOk ? l10n.statusOperational : l10n.statusDown,
        ),
        const SizedBox(height: 12),
        _ServiceStatusCard(
          title: l10n.aiService,
          subtitle: 'Mental Health Intelligence Service',
          icon: Icons.psychology_rounded,
          isHealthy: health.isAiOk,
          statusLabel: health.isAiOk ? l10n.statusOperational : l10n.statusDown,
        ),
      ],
    );
  }

  Widget _buildErrorCard(BuildContext context, WidgetRef ref, String error) {
    final l10n = context.l10n;
    return Card(
      color: Theme.of(context).colorScheme.errorContainer.withValues(alpha: 0.3),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(
              Icons.error_outline_rounded,
              color: Theme.of(context).colorScheme.error,
              size: 40,
            ),
            const SizedBox(height: 8),
            Text(
              l10n.unexpectedError,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              error,
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () => ref.read(healthControllerProvider.notifier).refresh(),
              child: Text(l10n.retry),
            ),
          ],
        ),
      ),
    );
  }
}

class _ServiceStatusCard extends StatelessWidget {
  const _ServiceStatusCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.isHealthy,
    required this.statusLabel,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final bool isHealthy;
  final String statusLabel;

  @override
  Widget build(BuildContext context) {
    final statusColor = isHealthy ? const Color(0xFF2E7D32) : const Color(0xFFC62828);
    final statusBg = isHealthy ? const Color(0xFFE8F5E9) : const Color(0xFFFFEBEE);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: Theme.of(context).colorScheme.primary,
                size: 28,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.outline,
                        ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: statusBg,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: statusColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    statusLabel,
                    style: TextStyle(
                      color: statusColor,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
