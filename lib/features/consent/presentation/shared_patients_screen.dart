import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:healthdastaan/core/l10n/error_message.dart';
import 'package:healthdastaan/core/widgets/app_design_system_components.dart';
import 'package:healthdastaan/core/widgets/clinical_shimmer_loaders.dart';
import 'package:healthdastaan/features/consent/application/shared_patients_controller.dart';

/// Doctor's Shared Patients list using GET /v1/shared/patients (UC-08).
class SharedPatientsScreen extends ConsumerWidget {
  const SharedPatientsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sharedAsync = ref.watch(sharedPatientsControllerProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Shared Patients')),
      body: RefreshIndicator(
        onRefresh: () =>
            ref.read(sharedPatientsControllerProvider.notifier).refresh(),
        child: sharedAsync.when(
          loading: () => const ClinicalListShimmer(),
          error: (err, _) => ListView(
            padding: const EdgeInsets.all(20),
            children: [
              AppErrorState(
                errorMessage: localizedError(context, err),
                onRetry: () => ref
                    .read(sharedPatientsControllerProvider.notifier)
                    .refresh(),
              ),
            ],
          ),
          data: (patients) {
            if (patients.isEmpty) {
              return ListView(
                padding: const EdgeInsets.all(20),
                children: const [
                  AppEmptyState(
                    title: 'No Shared Patients',
                    description:
                        'Patients who grant you active clinical consent will appear here.',
                    icon: Icons.people_outline_rounded,
                  ),
                ],
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: patients.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (ctx, idx) {
                final patient = patients[idx];
                final scopes = patient.consents
                    .map((c) => '${c.dataType} (${c.accessType})')
                    .join(', ');
                return AppCard(
                  onTap: () => context.push(
                    Uri(
                      path: '/shared/patient-summary',
                      queryParameters: {
                        'patientId': patient.patientId,
                        'name': patient.displayName,
                      },
                    ).toString(),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.person_rounded, size: 28),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  patient.displayName,
                                  style: Theme.of(ctx).textTheme.titleSmall
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                ),
                                if (patient.gender != null ||
                                    patient.age != null)
                                  Text(
                                    '${patient.gender ?? ''} ${patient.age != null ? '• ${patient.age} yrs' : ''}'
                                        .trim(),
                                    style: Theme.of(ctx).textTheme.bodySmall,
                                  ),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right_rounded),
                        ],
                      ),
                      if (scopes.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          'Consent Scope: $scopes',
                          style: Theme.of(ctx).textTheme.bodySmall?.copyWith(
                            color: Theme.of(ctx).colorScheme.primary,
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
