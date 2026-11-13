import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:healthdastaan/app/theme/app_theme.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';
import 'package:healthdastaan/core/widgets/clinical_vitality_components.dart';
import 'package:healthdastaan/features/home/presentation/home_shell_screen.dart';
import 'package:healthdastaan/features/phr/application/conditions_controller.dart';
import 'package:healthdastaan/features/phr/application/documents_controller.dart';
import 'package:healthdastaan/features/phr/application/observations_controller.dart';
import 'package:healthdastaan/features/phr/application/patient_profile_controller.dart';

/// Main Book of Life PHR (Personal Health Record) Hub Screen.
/// Connects longitudinal medical records, vitals telemetry, conditions, documents, and demographics.
class BookOfLifeTabScreen extends ConsumerWidget {
  const BookOfLifeTabScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final vitality = context.vitality;
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    final profileAsync = ref.watch(patientProfileControllerProvider);
    final observationsAsync = ref.watch(observationsControllerProvider);
    final conditionsAsync = ref.watch(conditionsControllerProvider);
    final documentsAsync = ref.watch(documentsControllerProvider);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Open Menu',
          icon: const Icon(Icons.menu_rounded),
          onPressed: () => HomeShellScreen.scaffoldKey.currentState?.openDrawer(),
        ),
        title: Text(l10n.tabBookOfLife),
        actions: [
          IconButton(
            tooltip: 'Patient Profile & Identifiers',
            icon: const Icon(Icons.person_pin_rounded),
            onPressed: () => context.push('/phr/profile'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await Future.wait([
            ref.read(patientProfileControllerProvider.notifier).refresh(),
            ref.read(observationsControllerProvider.notifier).refresh(),
            ref.read(conditionsControllerProvider.notifier).refresh(),
            ref.read(documentsControllerProvider.notifier).refresh(),
          ]);
        },
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          children: [
            // Patient Profile Hero Summary Card
            profileAsync.when(
              loading: () => const LinearProgressIndicator(),
              error: (err, stack) => ClinicalCard(
                telemetryState: ClinicalTelemetryState.attention,
                child: Text('Failed to load profile: $err', style: textTheme.bodySmall),
              ),
              data: (profile) => ClinicalCard(
                telemetryState: ClinicalTelemetryState.cleared,
                onTap: () => context.push('/phr/profile'),
                child: Row(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        gradient: vitality.brandGradient,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          profile.initials,
                          style: textTheme.titleMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            profile.fullName,
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Blood Type: ${profile.bloodType ?? "O+"} • Identifiers: ${profile.identifiers.length}',
                            style: textTheme.bodySmall?.copyWith(
                              color: colorScheme.outline,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Quick Actions Bar
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => context.push('/phr/observations/add'),
                    icon: const Icon(Icons.favorite_rounded, size: 18),
                    label: const Text('Log Vital'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => context.push('/phr/documents/upload'),
                    icon: const Icon(Icons.cloud_upload_rounded, size: 18),
                    label: const Text('Upload Report'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Section 1: Vitals & Telemetry
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.vitalsTitle,
                  style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
                TextButton(
                  onPressed: () => context.push('/phr/observations'),
                  child: const Text('View All'),
                ),
              ],
            ),
            const SizedBox(height: 8),

            observationsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) => Text('Error loading vitals: $err', style: textTheme.bodySmall),
              data: (paginated) {
                if (paginated.items.isEmpty) {
                  return ClinicalCard(
                    child: Text('No vitals recorded yet. Tap "Log Vital" to record your heart rate or BP.', style: textTheme.bodySmall),
                  );
                }

                final recentVitals = paginated.items.take(2).toList();
                return Column(
                  children: recentVitals.map((obs) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: ClinicalVitalsTracker(
                        label: obs.codeDisplay,
                        value: obs.formattedValue,
                        unit: obs.formattedUnit,
                        progress: (obs.valueNumeric != null ? (obs.valueNumeric! / 150).clamp(0.1, 1.0) : 0.75),
                        icon: obs.category == 'vital_signs' ? Icons.favorite_rounded : Icons.science_rounded,
                        statusText: obs.isActive ? 'Active Telemetry' : 'Archived',
                      ),
                    );
                  }).toList(),
                );
              },
            ),
            const SizedBox(height: 24),

            // Section 2: Active Conditions & Diagnoses
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.conditionsTitle,
                  style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
                TextButton(
                  onPressed: () => context.push('/phr/conditions'),
                  child: const Text('View All'),
                ),
              ],
            ),
            const SizedBox(height: 8),

            conditionsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) => Text('Error loading conditions: $err', style: textTheme.bodySmall),
              data: (paginated) {
                if (paginated.items.isEmpty) {
                  return ClinicalCard(
                    child: Text('No active conditions or diagnoses recorded.', style: textTheme.bodySmall),
                  );
                }

                final topConditions = paginated.items.take(2).toList();
                return Column(
                  children: topConditions.map((cond) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: ClinicalCard(
                        telemetryState: cond.isActive ? ClinicalTelemetryState.attention : ClinicalTelemetryState.cleared,
                        onTap: () => context.push('/phr/conditions'),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(cond.codeDisplay, style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                            ClinicalStatusChip(
                              label: cond.clinicalStatus.toUpperCase(),
                              type: cond.isActive ? ClinicalChipType.urgent : ClinicalChipType.normal,
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            ),
            const SizedBox(height: 24),

            // Section 3: Medical Documents & Reports
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.documentsTitle,
                  style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
                TextButton(
                  onPressed: () => context.push('/phr/documents'),
                  child: const Text('View All'),
                ),
              ],
            ),
            const SizedBox(height: 8),

            documentsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) => Text('Error loading documents: $err', style: textTheme.bodySmall),
              data: (paginated) {
                if (paginated.items.isEmpty) {
                  return ClinicalCard(
                    child: Text('No clinical documents uploaded yet.', style: textTheme.bodySmall),
                  );
                }

                final topDocs = paginated.items.take(2).toList();
                return Column(
                  children: topDocs.map((doc) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: ClinicalCard(
                        onTap: () => context.push('/phr/documents'),
                        child: Row(
                          children: [
                            Icon(doc.isPdf ? Icons.picture_as_pdf_rounded : Icons.insert_drive_file_rounded, color: vitality.brandCyan),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(doc.fileName, style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                                  Text('${doc.docTypeDisplay} • ${doc.formattedSize}', style: textTheme.bodySmall?.copyWith(color: colorScheme.outline)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
