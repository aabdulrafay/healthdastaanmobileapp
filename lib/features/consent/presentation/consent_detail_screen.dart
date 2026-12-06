import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:healthdastaan/core/error/app_exception.dart';
import 'package:healthdastaan/core/l10n/error_message.dart';
import 'package:healthdastaan/core/widgets/clinical_vitality_components.dart';
import 'package:healthdastaan/features/consent/application/my_consents_controller.dart';
import 'package:healthdastaan/features/consent/data/models/consent_model.dart';

/// Screen inspecting full details of a specific consent policy with revocation controls.
class ConsentDetailScreen extends ConsumerStatefulWidget {
  const ConsentDetailScreen({
    required this.consent,
    super.key,
  });

  final ConsentModel consent;

  @override
  ConsumerState<ConsentDetailScreen> createState() =>
      _ConsentDetailScreenState();
}

class _ConsentDetailScreenState extends ConsumerState<ConsentDetailScreen> {
  late ConsentModel _currentConsent;
  bool _isWithdrawing = false;

  @override
  void initState() {
    super.initState();
    _currentConsent = widget.consent;
  }

  Future<void> _showWithdrawDialog() async {
    final reasonController = TextEditingController();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Color(0xFFBA1A1A)),
            SizedBox(width: 10),
            Text('Withdraw Consent Access?'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Revoking this consent policy will immediately terminate practitioner access and trigger the purge of vector embeddings tied to this consent.',
            ),
            const SizedBox(height: 16),
            TextField(
              controller: reasonController,
              decoration: const InputDecoration(
                labelText: 'Reason for Withdrawal (Optional)',
                hintText: 'e.g. Consultation completed',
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
              'Confirm Withdrawal',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      setState(() => _isWithdrawing = true);
      try {
        final updated = await ref
            .read(myConsentsControllerProvider.notifier)
            .withdrawConsent(
              _currentConsent.id,
              withdrawnReason: reasonController.text.trim(),
            );
        if (mounted) {
          setState(() {
            _currentConsent = updated;
            _isWithdrawing = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              backgroundColor: Color(0xFF00875A),
              behavior: SnackBarBehavior.floating,
              content: Text(
                'Consent policy withdrawn and vector embeddings purged.',
              ),
            ),
          );
        }
      } on AppException catch (e) {
        if (mounted) {
          setState(() => _isWithdrawing = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(localizedError(context, e)),
              backgroundColor: const Color(0xFFBA1A1A),
            ),
          );
        }
      } on Object catch (e) {
        if (mounted) {
          setState(() => _isWithdrawing = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(e.toString()),
              backgroundColor: const Color(0xFFBA1A1A),
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    ClinicalTelemetryState telemetryState;
    ClinicalChipType chipType;
    if (_currentConsent.isActive) {
      telemetryState = ClinicalTelemetryState.cleared;
      chipType = ClinicalChipType.normal;
    } else if (_currentConsent.isWithdrawn) {
      telemetryState = ClinicalTelemetryState.monitoring;
      chipType = ClinicalChipType.review;
    } else {
      telemetryState = ClinicalTelemetryState.attention;
      chipType = ClinicalChipType.urgent;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Consent Policy Detail'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Header Policy Card
          ClinicalCard(
            telemetryState: telemetryState,
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        _currentConsent.grantee?.displayName ??
                            'Healthcare Provider',
                        style: textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    ClinicalStatusChip(
                      label: _currentConsent.status.toUpperCase(),
                      type: chipType,
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Grantee Type: ${_currentConsent.granteeTypeDisplay}',
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.outline,
                  ),
                ),
                if (_currentConsent.grantee?.registrationNumber != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    'Registration #: ${_currentConsent.grantee!.registrationNumber}',
                    style: textTheme.bodySmall?.copyWith(
                      color: colorScheme.outline,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Policy Parameters Section
          Text(
            'Authorization Parameters',
            style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          ClinicalCard(
            child: Column(
              children: [
                _DetailRow(
                  icon: Icons.folder_special_outlined,
                  label: 'Clinical Data Scope',
                  value: _currentConsent.dataTypeDisplay,
                ),
                const Divider(height: 24),
                _DetailRow(
                  icon: Icons.verified_outlined,
                  label: 'Medical Purpose',
                  value: _currentConsent.purposeDisplay,
                ),
                const Divider(height: 24),
                _DetailRow(
                  icon: Icons.event_available_outlined,
                  label: 'Period Start',
                  value: _currentConsent.formattedPeriodStart,
                ),
                const Divider(height: 24),
                _DetailRow(
                  icon: Icons.event_busy_outlined,
                  label: 'Period End',
                  value: _currentConsent.formattedPeriodEnd,
                ),
                const Divider(height: 24),
                _DetailRow(
                  icon: Icons.access_time_outlined,
                  label: 'Granted At',
                  value: _currentConsent.formattedGrantedAt,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Notes & Reason Section
          if (_currentConsent.notes != null &&
              _currentConsent.notes!.isNotEmpty) ...[
            Text(
              'Authorization Notes',
              style: textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            ClinicalCard(
              child: Text(_currentConsent.notes!, style: textTheme.bodyMedium),
            ),
            const SizedBox(height: 20),
          ],

          if (_currentConsent.isWithdrawn &&
              _currentConsent.withdrawnReason != null) ...[
            Text(
              'Withdrawal Reason',
              style: textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: colorScheme.error,
              ),
            ),
            const SizedBox(height: 8),
            ClinicalCard(
              telemetryState: ClinicalTelemetryState.attention,
              child: Text(
                _currentConsent.withdrawnReason!,
                style: textTheme.bodyMedium?.copyWith(color: colorScheme.error),
              ),
            ),
            const SizedBox(height: 20),
          ],

          // Action Button (Withdraw if Active)
          if (_currentConsent.isActive) ...[
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFBA1A1A),
                minimumSize: const Size(double.infinity, 50),
              ),
              icon: _isWithdrawing
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.block_rounded, color: Colors.white),
              label: Text(
                _isWithdrawing
                    ? 'Processing Withdrawal...'
                    : 'Revoke & Withdraw Consent',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
              onPressed: _isWithdrawing ? null : _showWithdrawDialog,
            ),
          ] else ...[
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
              ),
              icon: const Icon(Icons.arrow_back_rounded),
              label: const Text('Back to Consents List'),
              onPressed: () => context.pop(),
            ),
          ],
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Row(
      children: [
        Icon(icon, size: 22, color: colorScheme.primary),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: textTheme.labelSmall?.copyWith(
                  color: colorScheme.outline,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
