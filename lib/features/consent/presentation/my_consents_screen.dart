import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:healthdastaan/app/theme/app_theme.dart';
import 'package:healthdastaan/core/l10n/error_message.dart';
import 'package:healthdastaan/core/widgets/clinical_shimmer_loaders.dart';
import 'package:healthdastaan/core/widgets/clinical_vitality_components.dart';
import 'package:healthdastaan/features/consent/application/my_consents_controller.dart';
import 'package:healthdastaan/features/consent/data/models/consent_model.dart';

/// Screen listing all consents granted by the authenticated patient.
class MyConsentsScreen extends ConsumerStatefulWidget {
  const MyConsentsScreen({super.key});

  @override
  ConsumerState<MyConsentsScreen> createState() => _MyConsentsScreenState();
}

class _MyConsentsScreenState extends ConsumerState<MyConsentsScreen> {
  String? _selectedStatus; // null = all, 'active', 'withdrawn', 'expired'

  @override
  Widget build(BuildContext context) {
    final vitality = context.vitality;
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final consentsAsync = ref.watch(myConsentsControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Consent & Privacy Governance'),
        actions: [
          IconButton(
            tooltip: 'View Access Audit Log',
            icon: const Icon(Icons.history_rounded),
            onPressed: () => context.push('/consent/access-log'),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: vitality.brandPrimary,
        icon: const Icon(Icons.add_moderator_rounded, color: Colors.white),
        label: const Text(
          'Grant New Access',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
        ),
        onPressed: () => context.push('/consent/grant'),
      ),
      body: Column(
        children: [
          // Filter Chips Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            color: colorScheme.surfaceContainerLow,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _FilterChip(
                    label: 'All Consents',
                    isSelected: _selectedStatus == null,
                    onSelected: () {
                      setState(() => _selectedStatus = null);
                      unawaited(
                        ref
                            .read(myConsentsControllerProvider.notifier)
                            .filterByStatus(null),
                      );
                    },
                  ),
                  const SizedBox(width: 8),
                  _FilterChip(
                    label: 'Active',
                    isSelected: _selectedStatus == 'active',
                    onSelected: () {
                      setState(() => _selectedStatus = 'active');
                      unawaited(
                        ref
                            .read(myConsentsControllerProvider.notifier)
                            .filterByStatus('active'),
                      );
                    },
                  ),
                  const SizedBox(width: 8),
                  _FilterChip(
                    label: 'Withdrawn',
                    isSelected: _selectedStatus == 'withdrawn',
                    onSelected: () {
                      setState(() => _selectedStatus = 'withdrawn');
                      unawaited(
                        ref
                            .read(myConsentsControllerProvider.notifier)
                            .filterByStatus('withdrawn'),
                      );
                    },
                  ),
                  const SizedBox(width: 8),
                  _FilterChip(
                    label: 'Expired',
                    isSelected: _selectedStatus == 'expired',
                    onSelected: () {
                      setState(() => _selectedStatus = 'expired');
                      unawaited(
                        ref
                            .read(myConsentsControllerProvider.notifier)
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
                        .read(myConsentsControllerProvider.notifier)
                        .refresh(),
                    child: ListView(
                      padding: const EdgeInsets.all(32),
                      children: [
                        const SizedBox(height: 60),
                        Icon(
                          Icons.shield_outlined,
                          size: 72,
                          color: colorScheme.outline.withValues(alpha: 0.5),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No Consents Granted Yet',
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'You hold absolute control over your health records. Grant access to trusted doctors or healthcare facilities when you need medical care.',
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
                            .read(myConsentsControllerProvider.notifier)
                            .loadNextPage(),
                      );
                    }
                    return false;
                  },
                  child: RefreshIndicator(
                    onRefresh: () => ref
                        .read(myConsentsControllerProvider.notifier)
                        .refresh(),
                    child: ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: paginatedList.items.length,
                      itemBuilder: (context, index) {
                        final consent = paginatedList.items[index];
                        return _ConsentCard(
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
                onRefresh: () =>
                    ref.read(myConsentsControllerProvider.notifier).refresh(),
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
                      'Failed to load consents',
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

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.onSelected,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final vitality = context.vitality;
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => onSelected(),
      selectedColor: vitality.brandPrimary.withValues(alpha: 0.15),
      labelStyle: TextStyle(
        color: isSelected
            ? vitality.brandPrimary
            : Theme.of(context).colorScheme.onSurface,
        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
      ),
    );
  }
}

class _ConsentCard extends ConsumerWidget {
  const _ConsentCard({
    required this.consent,
    required this.onTap,
  });

  final ConsentModel consent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
      child: ClinicalCard(
        telemetryState: telemetryState,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      consent.grantee?.displayName ?? 'Healthcare Provider',
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  ClinicalStatusChip(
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
                        'Ends: ${consent.formattedPeriodEnd}',
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.outline,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              if (consent.isActive) ...[
                const Divider(height: 16),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    style: TextButton.styleFrom(
                      foregroundColor: colorScheme.error,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      minimumSize: const Size(100, 36),
                    ),
                    icon: const Icon(Icons.block_rounded, size: 16),
                    label: const Text(
                      'Revoke Access',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    onPressed: () => _confirmQuickRevoke(context, ref),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmQuickRevoke(BuildContext context, WidgetRef ref) async {
    final reasonController = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.block_rounded, color: Color(0xFFBA1A1A)),
            SizedBox(width: 10),
            Text('Revoke Access Consent?'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Are you sure you want to revoke data access from ${consent.grantee?.displayName ?? "this provider"}?',
            ),
            const SizedBox(height: 12),
            TextField(
              controller: reasonController,
              decoration: const InputDecoration(
                labelText: 'Reason for Withdrawal (Optional)',
                hintText: 'e.g. Care completed',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Keep Active'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFBA1A1A),
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text(
              'Revoke Access',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await ref
          .read(myConsentsControllerProvider.notifier)
          .withdrawConsent(
            consent.id,
            withdrawnReason: reasonController.text.trim(),
          );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: Color(0xFF00875A),
            behavior: SnackBarBehavior.floating,
            content: Text('Access consent revoked.'),
          ),
        );
      }
    }
  }
}
