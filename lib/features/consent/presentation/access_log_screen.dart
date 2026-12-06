import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:healthdastaan/core/l10n/error_message.dart';
import 'package:healthdastaan/core/widgets/clinical_shimmer_loaders.dart';
import 'package:healthdastaan/core/widgets/clinical_vitality_components.dart';
import 'package:healthdastaan/features/consent/application/access_log_controller.dart';
import 'package:healthdastaan/features/consent/data/models/access_log_model.dart';

/// Screen displaying the patient's append-only forensic access audit log.
class AccessLogScreen extends ConsumerStatefulWidget {
  const AccessLogScreen({super.key});

  @override
  ConsumerState<AccessLogScreen> createState() => _AccessLogScreenState();
}

class _AccessLogScreenState extends ConsumerState<AccessLogScreen> {
  String? _selectedOutcome; // null = all, 'granted', 'denied'

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final logsAsync = ref.watch(accessLogControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Access Audit Trail'),
      ),
      body: Column(
        children: [
          // Filter Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            color: colorScheme.surfaceContainerLow,
            child: Row(
              children: [
                FilterChip(
                  label: const Text('All Activity'),
                  selected: _selectedOutcome == null,
                  onSelected: (_) {
                    setState(() => _selectedOutcome = null);
                    unawaited(
                      ref
                          .read(accessLogControllerProvider.notifier)
                          .filterByOutcome(null),
                    );
                  },
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('Granted'),
                  selected: _selectedOutcome == 'granted',
                  onSelected: (_) {
                    setState(() => _selectedOutcome = 'granted');
                    unawaited(
                      ref
                          .read(accessLogControllerProvider.notifier)
                          .filterByOutcome('granted'),
                    );
                  },
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('Denied'),
                  selected: _selectedOutcome == 'denied',
                  onSelected: (_) {
                    setState(() => _selectedOutcome = 'denied');
                    unawaited(
                      ref
                          .read(accessLogControllerProvider.notifier)
                          .filterByOutcome('denied'),
                    );
                  },
                ),
              ],
            ),
          ),

          // Main Access Log List
          Expanded(
            child: logsAsync.when(
              data: (paginatedList) {
                if (paginatedList.items.isEmpty) {
                  return RefreshIndicator(
                    onRefresh: () => ref
                        .read(accessLogControllerProvider.notifier)
                        .refresh(),
                    child: ListView(
                      padding: const EdgeInsets.all(32),
                      children: [
                        const SizedBox(height: 60),
                        Icon(
                          Icons.rule_folder_outlined,
                          size: 72,
                          color: colorScheme.outline.withValues(alpha: 0.5),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No Access Activity Logged Yet',
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Every evaluation, read, and consent mutation is immutably recorded in the forensic audit trail.',
                          style: textTheme.bodyMedium?.copyWith(
                            color: colorScheme.outline,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  );
                }

                return NotificationListener<ScrollNotification>(
                  onNotification: (scrollInfo) {
                    if (scrollInfo.metrics.pixels >=
                        scrollInfo.metrics.maxScrollExtent - 200) {
                      unawaited(
                        ref
                            .read(accessLogControllerProvider.notifier)
                            .loadNextPage(),
                      );
                    }
                    return false;
                  },
                  child: RefreshIndicator(
                    onRefresh: () => ref
                        .read(accessLogControllerProvider.notifier)
                        .refresh(),
                    child: ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: paginatedList.items.length,
                      itemBuilder: (context, index) {
                        final log = paginatedList.items[index];
                        return _AccessLogCard(log: log);
                      },
                    ),
                  ),
                );
              },
              loading: () => const ClinicalListShimmer(),
              error: (err, _) => RefreshIndicator(
                onRefresh: () =>
                    ref.read(accessLogControllerProvider.notifier).refresh(),
                child: ListView(
                  padding: const EdgeInsets.all(24),
                  children: [
                    const SizedBox(height: 60),
                    Icon(
                      Icons.error_outline_rounded,
                      size: 64,
                      color: colorScheme.error,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Failed to load access audit log',
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      localizedError(context, err),
                      style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.outline,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AccessLogCard extends StatelessWidget {
  const _AccessLogCard({required this.log});

  final AccessLogModel log;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    final isGranted = log.isGranted;
    final chipType = isGranted
        ? ClinicalChipType.normal
        : ClinicalChipType.urgent;
    final telemetryState = isGranted
        ? ClinicalTelemetryState.cleared
        : ClinicalTelemetryState.attention;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: ClinicalCard(
        telemetryState: telemetryState,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    log.actionCodeDisplay,
                    style: textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                ClinicalStatusChip(
                  label: log.outcome.toUpperCase(),
                  type: chipType,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              log.humanDescription,
              style: textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.category_outlined,
                      size: 16,
                      color: colorScheme.outline,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Resource: ${log.resourceType}',
                      style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.outline,
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Icon(
                      Icons.access_time_rounded,
                      size: 16,
                      color: colorScheme.outline,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      log.formattedRecordedAt,
                      style: textTheme.labelSmall?.copyWith(
                        color: colorScheme.outline,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
