import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:healthdastaan/app/theme/app_theme.dart';
import 'package:healthdastaan/core/l10n/error_message.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';
import 'package:healthdastaan/core/widgets/clinical_shimmer_loaders.dart';
import 'package:healthdastaan/core/widgets/clinical_vitality_components.dart';
import 'package:healthdastaan/features/home/presentation/home_shell_screen.dart';
import 'package:healthdastaan/features/phr/application/conditions_controller.dart';
import 'package:healthdastaan/features/phr/application/documents_controller.dart';
import 'package:healthdastaan/features/phr/application/observations_controller.dart';
import 'package:healthdastaan/features/phr/application/patient_profile_controller.dart';
import 'package:healthdastaan/features/phr/data/phr_repository_impl.dart';

/// Main Book of Life PHR (Personal Health Record) Hub Screen.
/// Uses Segmented Tab Sections and Quick-Action Speed Dial to eliminate UI overcrowding.
class BookOfLifeTabScreen extends ConsumerStatefulWidget {
  const BookOfLifeTabScreen({super.key});

  @override
  ConsumerState<BookOfLifeTabScreen> createState() =>
      _BookOfLifeTabScreenState();
}

class _BookOfLifeTabScreenState extends ConsumerState<BookOfLifeTabScreen> {
  // TODO(rafay): Replace segmented PHR views with GET /v1/phr/me/timeline once implemented on backend (API_CATALOGUE).
  int _activeSegment =
      0; // 0: Overview & Vitals, 1: Diagnoses & Conditions, 2: Lab Reports & Documents

  Future<void> _exportFhirBundle(BuildContext context) async {
    try {
      final bundle = await ref
          .read(phrRepositoryProvider)
          .exportFhirEverything();
      final pretty = const JsonEncoder.withIndent('  ').convert(bundle);
      if (!context.mounted) return;
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('FHIR R4 Bundle Export'),
          content: SizedBox(
            width: 360,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(context.l10n.fhirReadOnlyNotice),
                SizedBox(
                  height: 280,
                  child: SingleChildScrollView(child: Text(pretty)),
                ),
              ],
            ),
          ),
          actions: [
            ElevatedButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Close'),
            ),
          ],
        ),
      );
    } on Object catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(localizedError(context, e))),
        );
      }
    }
  }

  void _showQuickActionSpeedDial(BuildContext context) {
    unawaited(
      showModalBottomSheet<void>(
        context: context,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        builder: (modalCtx) {
          return Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Add Clinical Record',
                  style: Theme.of(modalCtx).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 16),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0x1A00875A),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.favorite_rounded,
                      color: Color(0xFF00875A),
                    ),
                  ),
                  title: const Text(
                    'Log Vital Sign',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: const Text(
                    'Heart rate, Blood Pressure, SpO2, Temperature, Glucose',
                  ),
                  onTap: () {
                    Navigator.of(modalCtx).pop();
                    unawaited(context.push('/phr/observations/add'));
                  },
                ),
                const Divider(height: 16),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0x1F00A896),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.cloud_upload_rounded,
                      color: Color(0xFF00A896),
                    ),
                  ),
                  title: const Text(
                    'Upload Medical Report',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: const Text(
                    'Upload lab test PDF, JPEG scan, or clinical report attachment',
                  ),
                  onTap: () {
                    Navigator.of(modalCtx).pop();
                    unawaited(context.push('/phr/documents/upload'));
                  },
                ),
                const Divider(height: 16),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0x1A0B3C78),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.healing_rounded,
                      color: Color(0xFF0B3C78),
                    ),
                  ),
                  title: const Text(
                    'Record Diagnosis / Condition',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: const Text(
                    'View or add diagnostic conditions and clinical status',
                  ),
                  onTap: () {
                    Navigator.of(modalCtx).pop();
                    unawaited(context.push('/phr/conditions'));
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
          onPressed: () =>
              HomeShellScreen.scaffoldKey.currentState?.openDrawer(),
        ),
        title: Text(l10n.tabBookOfLife),
        actions: [
          IconButton(
            tooltip: 'Emergency Contacts (ICE)',
            icon: const Icon(Icons.contact_emergency_outlined),
            onPressed: () => context.push('/phr/contacts'),
          ),
          IconButton(
            tooltip: 'Export FHIR R4 Bundle',
            icon: const Icon(Icons.download_rounded),
            onPressed: () => _exportFhirBundle(context),
          ),
          IconButton(
            tooltip: 'Patient Profile & Identifiers',
            icon: const Icon(Icons.person_pin_rounded),
            onPressed: () => context.push('/phr/profile'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: vitality.brandPrimary,
        child: const Icon(Icons.add_rounded, color: Colors.white, size: 28),
        onPressed: () => _showQuickActionSpeedDial(context),
      ),
      body: Column(
        children: [
          // Segmented Navigation Control Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            color: colorScheme.surfaceContainerLow,
            child: SizedBox(
              width: double.infinity,
              child: SegmentedButton<int>(
                segments: const [
                  ButtonSegment(
                    value: 0,
                    label: Text('Overview'),
                    icon: Icon(Icons.dashboard_outlined),
                  ),
                  ButtonSegment(
                    value: 1,
                    label: Text('Diagnoses'),
                    icon: Icon(Icons.healing_outlined),
                  ),
                  ButtonSegment(
                    value: 2,
                    label: Text('Reports'),
                    icon: Icon(Icons.folder_open_outlined),
                  ),
                ],
                selected: {_activeSegment},
                onSelectionChanged: (selectedSet) {
                  setState(() => _activeSegment = selectedSet.first);
                },
              ),
            ),
          ),

          // Main Segment Content Area
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                await Future.wait([
                  ref.read(patientProfileControllerProvider.notifier).refresh(),
                  ref.read(observationsControllerProvider.notifier).refresh(),
                  ref.read(conditionsControllerProvider.notifier).refresh(),
                  ref.read(documentsControllerProvider.notifier).refresh(),
                ]);
              },
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  // SEGMENT 0: Overview & Vitals
                  if (_activeSegment == 0) ...[
                    // Patient Profile Hero Summary
                    profileAsync.when(
                      loading: () => const ClinicalCardShimmer(height: 80),
                      error: (err, stack) => ClinicalCard(
                        telemetryState: ClinicalTelemetryState.attention,
                        child: Text(
                          localizedError(context, err),
                          style: textTheme.bodySmall,
                        ),
                      ),
                      data: (profile) => ClinicalCard(
                        telemetryState: ClinicalTelemetryState.cleared,
                        onTap: () => context.push('/phr/profile'),
                        child: Row(
                          children: [
                            ClinicalAvatarImage(
                              initials: profile.initials,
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
                    const SizedBox(height: 20),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          l10n.vitalsTitle,
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        TextButton(
                          onPressed: () => context.push('/phr/observations'),
                          child: const Text('View All'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    observationsAsync.when(
                      loading: () => const ClinicalListShimmer(),
                      error: (err, stack) => Text(
                        localizedError(context, err),
                        style: textTheme.bodySmall,
                      ),
                      data: (paginated) {
                        if (paginated.items.isEmpty) {
                          return ClinicalCard(
                            child: Text(
                              'No vitals recorded yet. Tap + to log your heart rate or BP.',
                              style: textTheme.bodySmall,
                            ),
                          );
                        }

                        final recentVitals = paginated.items.take(3).toList();
                        return Column(
                          children: recentVitals.map((obs) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: ClinicalVitalsTracker(
                                label: obs.codeDisplay,
                                value: obs.formattedValue,
                                unit: obs.formattedUnit,
                                progress: (obs.valueNumeric != null
                                    ? (obs.valueNumeric! / 150).clamp(0.1, 1.0)
                                    : 0.75),
                                icon: obs.category == 'vital_signs'
                                    ? Icons.favorite_rounded
                                    : Icons.science_rounded,
                                statusText: obs.isActive
                                    ? 'Active Telemetry'
                                    : 'Archived',
                              ),
                            );
                          }).toList(),
                        );
                      },
                    ),
                  ],

                  // SEGMENT 1: Active Conditions & Diagnoses
                  if (_activeSegment == 1) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          l10n.conditionsTitle,
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        TextButton(
                          onPressed: () => context.push('/phr/conditions'),
                          child: const Text('Full List'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    conditionsAsync.when(
                      loading: () => const ClinicalListShimmer(itemCount: 3),
                      error: (err, stack) => Text(
                        localizedError(context, err),
                        style: textTheme.bodySmall,
                      ),
                      data: (paginated) {
                        if (paginated.items.isEmpty) {
                          return ClinicalCard(
                            child: Text(
                              'No active conditions or diagnoses recorded.',
                              style: textTheme.bodySmall,
                            ),
                          );
                        }

                        return Column(
                          children: paginated.items.map((cond) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: ClinicalCard(
                                telemetryState: cond.isActive
                                    ? ClinicalTelemetryState.attention
                                    : ClinicalTelemetryState.cleared,
                                onTap: () => context.push('/phr/conditions'),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      cond.codeDisplay,
                                      style: textTheme.titleSmall?.copyWith(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    ClinicalStatusChip(
                                      label: cond.clinicalStatus.toUpperCase(),
                                      type: cond.isActive
                                          ? ClinicalChipType.urgent
                                          : ClinicalChipType.normal,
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

                  // SEGMENT 2: Medical Documents & Reports
                  if (_activeSegment == 2) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          l10n.documentsTitle,
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        TextButton(
                          onPressed: () => context.push('/phr/documents'),
                          child: const Text('Full Library'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    documentsAsync.when(
                      loading: () => const ClinicalListShimmer(itemCount: 3),
                      error: (err, stack) => Text(
                        localizedError(context, err),
                        style: textTheme.bodySmall,
                      ),
                      data: (paginated) {
                        if (paginated.items.isEmpty) {
                          return ClinicalCard(
                            child: Text(
                              'No clinical documents uploaded yet.',
                              style: textTheme.bodySmall,
                            ),
                          );
                        }

                        return Column(
                          children: paginated.items.map((doc) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: ClinicalCard(
                                onTap: () => context.push('/phr/documents'),
                                child: Row(
                                  children: [
                                    Icon(
                                      doc.isPdf
                                          ? Icons.picture_as_pdf_rounded
                                          : Icons.insert_drive_file_rounded,
                                      color: vitality.brandCyan,
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            doc.fileName,
                                            style: textTheme.titleSmall
                                                ?.copyWith(
                                                  fontWeight: FontWeight.w700,
                                                ),
                                          ),
                                          Text(
                                            '${doc.docTypeDisplay} • ${doc.formattedSize}',
                                            style: textTheme.bodySmall
                                                ?.copyWith(
                                                  color: colorScheme.outline,
                                                ),
                                          ),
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
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
