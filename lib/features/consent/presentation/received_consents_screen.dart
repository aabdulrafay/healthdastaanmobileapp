import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:healthdastaan/app/theme/app_theme.dart';
import 'package:healthdastaan/core/l10n/error_message.dart';
import 'package:healthdastaan/core/widgets/app_design_system_components.dart';
import 'package:healthdastaan/core/widgets/clinical_shimmer_loaders.dart';
import 'package:healthdastaan/core/widgets/clinical_vitality_components.dart';
import 'package:healthdastaan/features/consent/application/received_consents_controller.dart';
import 'package:healthdastaan/features/consent/data/models/consent_model.dart';

/// Screen displaying consents received by an authenticated healthcare practitioner from patients.
class ReceivedConsentsScreen extends ConsumerStatefulWidget {
  const ReceivedConsentsScreen({super.key});

  @override
  ConsumerState<ReceivedConsentsScreen> createState() =>
      _ReceivedConsentsScreenState();
}

class _ReceivedConsentsScreenState
    extends ConsumerState<ReceivedConsentsScreen> {
  String? _selectedStatus = 'active';

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final consentsAsync = ref.watch(receivedConsentsControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Received Patient Consents'),
        actions: [
          TextButton.icon(
            onPressed: () => context.push('/shared/patients'),
            icon: const Icon(Icons.people_outline_rounded),
            label: const Text('Shared Patients'),
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter Chips Bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            color: colorScheme.surfaceContainerLow,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  FilterChip(
                    label: const Text('Active Consents'),
                    selected: _selectedStatus == 'active',
                    onSelected: (_) {
                      setState(() => _selectedStatus = 'active');
                      unawaited(
                        ref
                            .read(receivedConsentsControllerProvider.notifier)
                            .filterByStatus('active'),
                      );
                    },
                  ),
                  const SizedBox(width: 8),
                  FilterChip(
                    label: const Text('All Received'),
                    selected: _selectedStatus == null,
                    onSelected: (_) {
                      setState(() => _selectedStatus = null);
                      unawaited(
                        ref
                            .read(receivedConsentsControllerProvider.notifier)
                            .filterByStatus(null),
                      );
                    },
                  ),
                  const SizedBox(width: 8),
                  FilterChip(
                    label: const Text('Withdrawn'),
                    selected: _selectedStatus == 'withdrawn',
                    onSelected: (_) {
                      setState(() => _selectedStatus = 'withdrawn');
                      unawaited(
                        ref
                            .read(receivedConsentsControllerProvider.notifier)
                            .filterByStatus('withdrawn'),
                      );
                    },
                  ),
                  const SizedBox(width: 8),
                  FilterChip(
                    label: const Text('Expired'),
                    selected: _selectedStatus == 'expired',
                    onSelected: (_) {
                      setState(() => _selectedStatus = 'expired');
                      unawaited(
                        ref
                            .read(receivedConsentsControllerProvider.notifier)
                            .filterByStatus('expired'),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),

          // Main Consents List
          Expanded(
            child: consentsAsync.when(
              data: (paginatedList) {
                if (paginatedList.items.isEmpty) {
                  return RefreshIndicator(
                    onRefresh: () => ref
                        .read(receivedConsentsControllerProvider.notifier)
                        .refresh(),
                    child: ListView(
                      padding: const EdgeInsets.all(20),
                      children: const [
                        AppEmptyState(
                          title: 'No Received Consents Found',
                          description:
                              'Patients who authorize data access will appear here in your care portal.',
                          icon: Icons.shield_outlined,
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
                            .read(receivedConsentsControllerProvider.notifier)
                            .loadNextPage(),
                      );
                    }
                    return false;
                  },
                  child: RefreshIndicator(
                    onRefresh: () => ref
                        .read(receivedConsentsControllerProvider.notifier)
                        .refresh(),
                    child: ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: paginatedList.items.length,
                      itemBuilder: (context, index) {
                        final consent = paginatedList.items[index];
                        return _ReceivedConsentCard(
                          consent: consent,
                          onTap: () =>
                              context.push('/consent/detail', extra: consent),
                        );
                      },
                    ),
                  ),
                );
              },
              loading: () => const ClinicalListShimmer(),
              error: (err, _) => RefreshIndicator(
                onRefresh: () => ref
                    .read(receivedConsentsControllerProvider.notifier)
                    .refresh(),
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    AppErrorState(
                      errorMessage: localizedError(context, err),
                      onRetry: () => ref
                          .read(receivedConsentsControllerProvider.notifier)
                          .refresh(),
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

class _ReceivedConsentCard extends StatelessWidget {
  const _ReceivedConsentCard({
    required this.consent,
    required this.onTap,
  });

  final ConsentModel consent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final vitality = context.vitality;
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    ClinicalTelemetryState telemetryState;
    ClinicalChipType chipType;
    if (consent.isActive) {
      telemetryState = ClinicalTelemetryState.cleared;
      chipType = ClinicalChipType.normal;
    } else if (consent.isWithdrawn) {
      telemetryState = ClinicalTelemetryState.monitoring;
      chipType = ClinicalChipType.review;
    } else {
      telemetryState = ClinicalTelemetryState.attention;
      chipType = ClinicalChipType.urgent;
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppCard(
        telemetryState: telemetryState,
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    consent.grantee?.displayName ??
                        'Patient Health Record Access',
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                AppStatusBadge(
                  label: consent.status.toUpperCase(),
                  type: chipType,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: vitality.brandPrimary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    consent.granteeTypeDisplay,
                    style: textTheme.labelSmall?.copyWith(
                      color: vitality.brandPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    consent.dataTypeDisplay,
                    style: textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.health_and_safety_outlined,
                      size: 16,
                      color: colorScheme.outline,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      consent.purposeDisplay,
                      style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.outline,
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Icon(
                      Icons.calendar_month_outlined,
                      size: 16,
                      color: colorScheme.outline,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Expires: ${consent.formattedPeriodEnd}',
                      style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.outline,
                        fontWeight: FontWeight.w600,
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
