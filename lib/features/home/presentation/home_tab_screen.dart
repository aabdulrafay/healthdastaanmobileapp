import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:healthdastaan/app/theme/app_theme.dart';
import 'package:healthdastaan/app/theme/theme_provider.dart';
import 'package:healthdastaan/core/config/app_config.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';
import 'package:healthdastaan/core/widgets/clinical_vitality_components.dart';

/// Home tab screen demonstrating the Clinical Vitality design system.
/// Bridges precision clinical health infrastructure with human-centered vitality.
class HomeTabScreen extends ConsumerWidget {
  const HomeTabScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final config = ref.watch(appConfigProvider);
    final currentLocale = ref.watch(localeProvider);
    final themeMode = ref.watch(themeModeProvider);
    final isDark = themeMode == ThemeMode.dark;
    final vitality = context.vitality;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                gradient: vitality.brandGradient,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.health_and_safety_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 10),
            Text(
              l10n.appTitle,
              style: textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
              ),
            ),
          ],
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
          IconButton(
            tooltip: l10n.systemStatusTitle,
            icon: const Icon(Icons.monitor_heart_outlined),
            onPressed: () => context.push('/status'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isDark
                    ? [const Color(0xFF111C2A), const Color(0xFF162436)]
                    : [const Color(0xFF002654), const Color(0xFF0B3C78)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: isDark ? const Color(0x3300B4D8) : Colors.transparent,
              ),
              boxShadow: [
                BoxShadow(
                  color: isDark
                      ? Colors.black.withValues(alpha: 0.4)
                      : vitality.brandPrimary.withValues(alpha: 0.2),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(9999),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: const BoxDecoration(
                              color: Color(0xFF0ED2B0),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'CLINICAL VITALITY',
                            style: textTheme.labelSmall?.copyWith(
                              color: const Color(0xFF9EF2E2),
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.2,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const ClinicalStatusChip(
                      label: 'System Active',
                      type: ClinicalChipType.normal,
                      icon: Icons.check_circle_rounded,
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Text(
                  'Precision Health,\nReimagined.',
                  style: (textTheme.headlineLarge ?? const TextStyle()).copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Interoperable personal health records with proactive physiological tracking.',
                  style: (textTheme.bodyMedium ?? const TextStyle()).copyWith(
                    color: Colors.white.withValues(alpha: 0.8),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF00A896),
                        foregroundColor: Colors.white,
                        minimumSize: const Size(120, 40),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onPressed: () => context.push('/status'),
                      child: const Text('Verify Telemetry'),
                    ),
                    const SizedBox(width: 12),
                    TextButton(
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.white.withValues(alpha: 0.9),
                      ),
                      onPressed: () {
                        ref.read(themeModeProvider.notifier).toggleTheme();
                      },
                      child: Text(isDark ? 'Switch to Light' : 'Switch to Dark'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Live Physiological Telemetry',
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const ClinicalStatusChip(
                label: 'Synced Just Now',
                type: ClinicalChipType.normal,
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Row(
            children: [
              Expanded(
                child: ClinicalVitalsTracker(
                  label: 'Heart Rate',
                  value: '72',
                  unit: 'bpm',
                  progress: 0.72,
                  icon: Icons.favorite_rounded,
                  statusText: 'Optimal',
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: ClinicalVitalsTracker(
                  label: 'Oxygen (SpO2)',
                  value: '99',
                  unit: '%',
                  progress: 0.99,
                  icon: Icons.air_rounded,
                  statusText: 'Cleared',
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const ClinicalVitalsTracker(
            label: 'Blood Pressure (Sys / Dia)',
            value: '120 / 80',
            unit: 'mmHg',
            progress: 0.65,
            icon: Icons.speed_rounded,
            statusText: 'Review Scheduled',
            chipType: ClinicalChipType.review,
          ),
          const SizedBox(height: 24),
          Text(
            'Recent Clinical Summary',
            style: textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          ClinicalCard(
            telemetryState: ClinicalTelemetryState.cleared,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Comprehensive Metabolic Panel',
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const ClinicalStatusChip(
                      label: 'Verified Normal',
                      type: ClinicalChipType.normal,
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Biomarker analysis completed with 0 flagged anomalies.',
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.outline,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          ClinicalCard(
            telemetryState: ClinicalTelemetryState.monitoring,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Mental Health Daily Check-in',
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const ClinicalStatusChip(
                      label: 'Active Tracking',
                      type: ClinicalChipType.review,
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Adaptive mood and stress survey scheduled for evening log.',
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.outline,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          ClinicalCard(
            telemetryState: ClinicalTelemetryState.attention,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: colorScheme.surfaceContainer,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(Icons.hub_rounded, size: 20, color: vitality.brandPrimary),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.systemStatusTitle,
                            style: textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            '${config.environment.displayName} • ${config.apiBaseUrl}',
                            style: textTheme.bodySmall?.copyWith(
                              color: colorScheme.outline,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: () => context.push('/status'),
                  icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                  label: Text(l10n.systemStatusTitle),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          ClinicalCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.languageLabel,
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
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
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}
