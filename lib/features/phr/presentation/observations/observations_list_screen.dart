import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:healthdastaan/app/theme/app_theme.dart';
import 'package:healthdastaan/core/l10n/error_message.dart';
import 'package:healthdastaan/core/widgets/app_design_system_components.dart';
import 'package:healthdastaan/core/widgets/clinical_shimmer_loaders.dart';
import 'package:healthdastaan/core/widgets/clinical_vitality_components.dart';
import 'package:healthdastaan/features/phr/application/observations_controller.dart';
import 'package:intl/intl.dart';

/// Screen displaying paginated list of clinical observations (vitals & labs) with category filtering.
class ObservationsListScreen extends ConsumerStatefulWidget {
  const ObservationsListScreen({super.key});

  @override
  ConsumerState<ObservationsListScreen> createState() =>
      _ObservationsListScreenState();
}

class _ObservationsListScreenState
    extends ConsumerState<ObservationsListScreen> {
  String? _selectedCategory;

  @override
  Widget build(BuildContext context) {
    final observationsAsync = ref.watch(observationsControllerProvider);
    final vitality = context.vitality;
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Vitals & Lab Findings'),
        actions: [
          IconButton(
            tooltip: 'Log Vital Sign',
            icon: const Icon(Icons.add_rounded),
            onPressed: () => context.push('/phr/observations/add'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          // Category Filtering Bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            color: colorScheme.surfaceContainerLow,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  FilterChip(
                    label: const Text('All Observations'),
                    selected: _selectedCategory == null,
                    onSelected: (_) {
                      setState(() => _selectedCategory = null);
                      unawaited(
                        ref
                            .read(observationsControllerProvider.notifier)
                            .filterByCategory(null),
                      );
                    },
                  ),
                  const SizedBox(width: 8),
                  FilterChip(
                    label: const Text('Vital Signs'),
                    selected: _selectedCategory == 'vital_signs',
                    onSelected: (_) {
                      setState(() => _selectedCategory = 'vital_signs');
                      unawaited(
                        ref
                            .read(observationsControllerProvider.notifier)
                            .filterByCategory('vital_signs'),
                      );
                    },
                  ),
                  const SizedBox(width: 8),
                  FilterChip(
                    label: const Text('Lab Findings'),
                    selected: _selectedCategory == 'laboratory',
                    onSelected: (_) {
                      setState(() => _selectedCategory = 'laboratory');
                      unawaited(
                        ref
                            .read(observationsControllerProvider.notifier)
                            .filterByCategory('laboratory'),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),

          // Content Area
          Expanded(
            child: RefreshIndicator(
              onRefresh: () =>
                  ref.read(observationsControllerProvider.notifier).refresh(),
              child: observationsAsync.when(
                loading: () => const ClinicalListShimmer(),
                error: (err, _) => ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    AppErrorState(
                      errorMessage: localizedError(context, err),
                      onRetry: () => ref
                          .read(observationsControllerProvider.notifier)
                          .refresh(),
                    ),
                  ],
                ),
                data: (paginated) {
                  if (paginated.items.isEmpty) {
                    return ListView(
                      padding: const EdgeInsets.all(20),
                      children: [
                        AppEmptyState(
                          title: 'No Observations Recorded',
                          description:
                              'Log your first heart rate, blood pressure, or lab finding.',
                          icon: Icons.speed_rounded,
                          actionLabel: 'Log Vital Reading',
                          onActionPressed: () =>
                              context.push('/phr/observations/add'),
                        ),
                      ],
                    );
                  }

                  return ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount:
                        paginated.items.length +
                        (paginated.meta.hasNextPage ? 1 : 0),
                    separatorBuilder: (ctx, i) => const SizedBox(height: 12),
                    itemBuilder: (ctx, index) {
                      if (index == paginated.items.length) {
                        unawaited(
                          ref
                              .read(observationsControllerProvider.notifier)
                              .loadNextPage(),
                        );
                        return const Center(
                          child: Padding(
                            padding: EdgeInsets.all(16),
                            child: CircularProgressIndicator(),
                          ),
                        );
                      }

                      final obs = paginated.items[index];
                      final dateFormatted = obs.effectiveTime != null
                          ? DateFormat(
                              'dd MMM yyyy, HH:mm',
                            ).format(DateTime.parse(obs.effectiveTime!))
                          : 'Recorded recently';

                      return AppCard(
                        telemetryState: obs.category == 'vital_signs'
                            ? ClinicalTelemetryState.cleared
                            : ClinicalTelemetryState.monitoring,
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: colorScheme.surfaceContainer,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                obs.category == 'vital_signs'
                                    ? Icons.monitor_heart_outlined
                                    : Icons.science_outlined,
                                color: vitality.brandCyan,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    obs.codeDisplay,
                                    style: textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    dateFormatted,
                                    style: textTheme.bodySmall?.copyWith(
                                      color: colorScheme.outline,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  obs.formattedValue,
                                  style: textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    color: vitality.brandPrimary,
                                  ),
                                ),
                                Text(
                                  obs.formattedUnit,
                                  style: textTheme.labelSmall?.copyWith(
                                    color: colorScheme.outline,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: vitality.brandPrimary,
        onPressed: () => context.push('/phr/observations/add'),
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text(
          'Log Vital',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}
