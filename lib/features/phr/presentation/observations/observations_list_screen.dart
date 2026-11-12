import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:healthdastaan/app/theme/app_theme.dart';
import 'package:healthdastaan/core/widgets/clinical_vitality_components.dart';
import 'package:healthdastaan/features/phr/application/observations_controller.dart';
import 'package:intl/intl.dart';

/// Screen displaying paginated list of clinical observations (vitals & labs) with category filtering.
class ObservationsListScreen extends ConsumerStatefulWidget {
  const ObservationsListScreen({super.key});

  @override
  ConsumerState<ObservationsListScreen> createState() => _ObservationsListScreenState();
}

class _ObservationsListScreenState extends ConsumerState<ObservationsListScreen> {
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
        ],
      ),
      body: Column(
        children: [
          // Filter Bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: colorScheme.surfaceContainerLow,
            child: Row(
              children: [
                FilterChip(
                  label: const Text('All Observations'),
                  selected: _selectedCategory == null,
                  onSelected: (_) {
                    setState(() => _selectedCategory = null);
                    unawaited(ref.read(observationsControllerProvider.notifier).filterByCategory(null));
                  },
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('Vitals Only'),
                  selected: _selectedCategory == 'vital_signs',
                  onSelected: (_) {
                    setState(() => _selectedCategory = 'vital_signs');
                    unawaited(ref.read(observationsControllerProvider.notifier).filterByCategory('vital_signs'));
                  },
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('Lab Findings'),
                  selected: _selectedCategory == 'laboratory',
                  onSelected: (_) {
                    setState(() => _selectedCategory = 'laboratory');
                    unawaited(ref.read(observationsControllerProvider.notifier).filterByCategory('laboratory'));
                  },
                ),
              ],
            ),
          ),

          // Content Area
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => ref.read(observationsControllerProvider.notifier).refresh(),
              child: observationsAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (err, stack) => ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    ClinicalCard(
                      telemetryState: ClinicalTelemetryState.attention,
                      child: Column(
                        children: [
                          Icon(Icons.error_outline_rounded, color: colorScheme.error, size: 40),
                          const SizedBox(height: 10),
                          Text('Failed to load observations', style: textTheme.titleSmall),
                          const SizedBox(height: 6),
                          Text(err.toString(), style: textTheme.bodySmall, textAlign: TextAlign.center),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: () => ref.read(observationsControllerProvider.notifier).refresh(),
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                data: (paginated) {
                  if (paginated.items.isEmpty) {
                    return ListView(
                      padding: const EdgeInsets.all(32),
                      children: [
                        Center(
                          child: Column(
                            children: [
                              Icon(Icons.speed_rounded, size: 64, color: colorScheme.outline),
                              const SizedBox(height: 16),
                              Text('No Observations Found', style: textTheme.titleMedium),
                              const SizedBox(height: 6),
                              Text('Log your first vital reading using the + button above.', style: textTheme.bodySmall, textAlign: TextAlign.center),
                            ],
                          ),
                        ),
                      ],
                    );
                  }

                  return ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: paginated.items.length + (paginated.meta.hasNextPage ? 1 : 0),
                    separatorBuilder: (ctx, i) => const SizedBox(height: 12),
                    itemBuilder: (ctx, index) {
                      if (index == paginated.items.length) {
                        // Pagination trigger
                        unawaited(ref.read(observationsControllerProvider.notifier).loadNextPage());
                        return const Center(
                          child: Padding(
                            padding: EdgeInsets.all(16),
                            child: CircularProgressIndicator(),
                          ),
                        );
                      }

                      final obs = paginated.items[index];
                      final dateFormatted = obs.effectiveTime != null
                          ? DateFormat('dd MMM yyyy, HH:mm').format(DateTime.parse(obs.effectiveTime!))
                          : 'Recorded recently';

                      return ClinicalCard(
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
                                obs.category == 'vital_signs' ? Icons.monitor_heart_outlined : Icons.science_outlined,
                                color: vitality.brandCyan,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(obs.codeDisplay, style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                                  const SizedBox(height: 2),
                                  Text(dateFormatted, style: textTheme.bodySmall?.copyWith(color: colorScheme.outline)),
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
                                  style: textTheme.labelSmall?.copyWith(color: colorScheme.outline),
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
        onPressed: () => context.push('/phr/observations/add'),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Log Vital'),
      ),
    );
  }
}
