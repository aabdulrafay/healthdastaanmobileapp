import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:healthdastaan/core/l10n/error_message.dart';
import 'package:healthdastaan/core/widgets/app_design_system_components.dart';
import 'package:healthdastaan/core/widgets/clinical_shimmer_loaders.dart';
import 'package:healthdastaan/features/consent/application/shared_patients_controller.dart';

/// Doctor's Shared Patient Summary screen using GET /v1/shared/patients/:patientId/summary (UC-08).
class SharedPatientSummaryScreen extends ConsumerWidget {
  const SharedPatientSummaryScreen({
    required this.patientId,
    super.key,
    this.patientName,
  });

  final String patientId;
  final String? patientName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summaryAsync = ref.watch(sharedPatientSummaryProvider(patientId));

    return Scaffold(
      appBar: AppBar(title: Text(patientName ?? 'Patient Summary')),
      body: summaryAsync.when(
        loading: () => const ClinicalListShimmer(),
        error: (err, _) => Padding(
          padding: const EdgeInsets.all(20),
          child: AppErrorState(
            errorMessage: localizedError(context, err),
            onRetry: () =>
                ref.invalidate(sharedPatientSummaryProvider(patientId)),
          ),
        ),
        data: (summary) {
          final hasAny =
              summary.latestVitals.isNotEmpty ||
              summary.allergies.isNotEmpty ||
              summary.activeConditions.isNotEmpty ||
              summary.medicationStatements.isNotEmpty ||
              summary.medicationRequests.isNotEmpty;

          if (!hasAny) {
            return const Padding(
              padding: EdgeInsets.all(20),
              child: AppEmptyState(
                title: 'No Consented Records',
                description:
                    'No clinical records are available within the consented data types.',
                icon: Icons.folder_open_rounded,
              ),
            );
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (summary.latestVitals.isNotEmpty) ...[
                Text(
                  'Latest Vitals',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                ...summary.latestVitals.map(
                  (v) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: AppCard(
                      child: Text(
                        '${v['codeDisplay'] ?? v['code']}: ${v['valueNumeric'] ?? v['valueString'] ?? ''} ${v['unit'] ?? ''}',
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
              if (summary.allergies.isNotEmpty) ...[
                Text(
                  'Allergies',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                ...summary.allergies.map(
                  (a) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: AppCard(
                      child: Text(
                        '${a['substanceDisplay'] ?? a['substanceCode']} (${a['severity'] ?? 'moderate'})',
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
              if (summary.activeConditions.isNotEmpty) ...[
                Text(
                  'Active Conditions',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                ...summary.activeConditions.map(
                  (c) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: AppCard(
                      child: Text(
                        '${c['codeDisplay'] ?? c['code']} (${c['clinicalStatus'] ?? 'active'})',
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
              if (summary.medicationStatements.isNotEmpty ||
                  summary.medicationRequests.isNotEmpty) ...[
                Text(
                  'Medications',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                ...[
                  ...summary.medicationStatements,
                  ...summary.medicationRequests,
                ].map(
                  (m) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: AppCard(
                      child: Text(
                        '${m['codeDisplay'] ?? m['code']} ${m['dosageText'] != null ? '• ${m['dosageText']}' : ''}',
                      ),
                    ),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}
