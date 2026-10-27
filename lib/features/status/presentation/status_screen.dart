import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:healthdastaan/app/theme/app_theme.dart';
import 'package:healthdastaan/app/theme/theme_provider.dart';
import 'package:healthdastaan/core/config/app_config.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';
import 'package:healthdastaan/core/widgets/clinical_vitality_components.dart';
import 'package:healthdastaan/features/status/application/health_controller.dart';
import 'package:healthdastaan/features/status/domain/health_status.dart';

/// Screen displaying backend REST API, database, and AI service connectivity.
/// Fully localized, RTL-aware, and aligned with the Clinical Vitality design system.
class StatusScreen extends ConsumerWidget {
  const StatusScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final healthAsync = ref.watch(healthControllerProvider);
    final config = ref.watch(appConfigProvider);
    final currentLocale = ref.watch(localeProvider);
    final themeMode = ref.watch(themeModeProvider);
    final isDark = themeMode == ThemeMode.dark;
    final vitality = context.vitality;
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.systemStatusTitle,
          style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            tooltip: isDark ? 'Switch to Light Mode' : 'Switch to Dark Mode',
            icon: Icon(
              isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
              color: isDark ? const Color(0xFFABC7FE) : vitality.brandPrimary,
            ),
            onPressed: () {
              ref.read(themeModeProvider.notifier).toggleTheme();
            },
          ),
          PopupMenuButton<AppLanguage>(
            tooltip: l10n.languageLabel,
            icon: const Icon(Icons.language_rounded),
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
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(healthControllerProvider.notifier).refresh(),
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          children: [
            // Environment info ClinicalCard
            ClinicalCard(
              telemetryState: ClinicalTelemetryState.monitoring,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        l10n.environmentLabel,
                        style: textTheme.titleSmall?.copyWith(
                          color: colorScheme.outline,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      ClinicalStatusChip(
                        label: config.environment.displayName.toUpperCase(),
                        type: ClinicalChipType.review,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    l10n.apiBaseUrlLabel,
                    style: textTheme.labelMedium?.copyWith(
                      color: colorScheme.outline,
                    ),
                  ),
                  const SizedBox(height: 4),
                  SelectableText(
                    config.apiBaseUrl,
                    style: textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: colorScheme.onSurface,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Services Status Title
            Text(
              l10n.systemStatusSubtitle,
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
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
                      CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(vitality.brandCyan),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        l10n.checkingStatus,
                        style: textTheme.bodyMedium,
                      ),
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
              icon: const Icon(Icons.refresh_rounded, size: 20),
              label: Text(l10n.refreshStatus),
            ),
            const SizedBox(height: 24),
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
    final colorScheme = Theme.of(context).colorScheme;

    return ClinicalCard(
      telemetryState: ClinicalTelemetryState.attention,
      child: Column(
        children: [
          Icon(
            Icons.error_outline_rounded,
            color: colorScheme.error,
            size: 40,
          ),
          const SizedBox(height: 10),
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
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: () => ref.read(healthControllerProvider.notifier).refresh(),
            child: Text(l10n.retry),
          ),
        ],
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
    final vitality = context.vitality;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return ClinicalCard(
      telemetryState: isHealthy
          ? ClinicalTelemetryState.cleared
          : ClinicalTelemetryState.attention,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: isHealthy ? vitality.brandCyan : colorScheme.error,
              size: 26,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.outline,
                  ),
                ),
              ],
            ),
          ),
          ClinicalStatusChip(
            label: statusLabel,
            type: isHealthy ? ClinicalChipType.normal : ClinicalChipType.urgent,
          ),
        ],
      ),
    );
  }
}
