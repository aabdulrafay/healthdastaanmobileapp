import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:healthdastaan/app/theme/app_theme.dart';
import 'package:healthdastaan/core/widgets/app_design_system_components.dart';
import 'package:healthdastaan/core/widgets/clinical_shimmer_loaders.dart';
import 'package:healthdastaan/core/widgets/clinical_vitality_components.dart';
import 'package:healthdastaan/features/phr/application/allergies_controller.dart';

/// Screen displaying clinical allergy & intolerance records for the authenticated patient.
class AllergiesListScreen extends ConsumerWidget {
  const AllergiesListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final allergiesAsync = ref.watch(allergiesControllerProvider);
    final vitality = context.vitality;
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Allergies & Intolerances'),
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(allergiesControllerProvider.notifier).refresh(),
        child: allergiesAsync.when(
          loading: () => const ClinicalListShimmer(),
          error: (err, _) => ListView(
            padding: const EdgeInsets.all(20),
            children: [
              AppErrorState(
                errorMessage: 'Failed to load allergies: $err',
                onRetry: () => ref.read(allergiesControllerProvider.notifier).refresh(),
              ),
            ],
          ),
          data: (paginated) {
            if (paginated.items.isEmpty) {
              return ListView(
                padding: const EdgeInsets.all(20),
                children: const [
                  AppEmptyState(
                    title: 'No Known Allergies',
                    description: 'No active clinical allergies or drug intolerances recorded.',
                    icon: Icons.check_circle_outline_rounded,
                  ),
                ],
              );
            }

            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: paginated.items.length,
              separatorBuilder: (ctx, i) => const SizedBox(height: 12),
              itemBuilder: (ctx, index) {
                final allergy = paginated.items[index];
                return AppCard(
                  telemetryState: allergy.isActive
                      ? ClinicalTelemetryState.attention
                      : ClinicalTelemetryState.cleared,
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: colorScheme.surfaceContainer,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          Icons.warning_amber_rounded,
                          color: vitality.brandAccent,
                          size: 26,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(allergy.substanceDisplay, style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                            const SizedBox(height: 2),
                            Text('Severity: ${allergy.severity}', style: textTheme.bodySmall?.copyWith(color: colorScheme.outline)),
                          ],
                        ),
                      ),
                      AppStatusBadge(
                        label: allergy.clinicalStatus.toUpperCase(),
                        type: allergy.isActive ? ClinicalChipType.urgent : ClinicalChipType.normal,
                      ),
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
