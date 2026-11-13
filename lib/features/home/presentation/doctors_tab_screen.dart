
import 'package:flutter/material.dart';
import 'package:healthdastaan/app/theme/app_theme.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';
import 'package:healthdastaan/core/widgets/clinical_vitality_components.dart';
import 'package:healthdastaan/features/home/presentation/home_shell_screen.dart';

/// Doctors tab styled with Clinical Vitality design system.
class DoctorsTabScreen extends StatelessWidget {
  const DoctorsTabScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final vitality = context.vitality;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Open Menu',
          icon: const Icon(Icons.menu_rounded),
          onPressed: () => HomeShellScreen.scaffoldKey.currentState?.openDrawer(),
        ),
        title: Text(l10n.tabDoctors),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          ClinicalCard(
            telemetryState: ClinicalTelemetryState.cleared,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surfaceContainer,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(Icons.medical_services_outlined, color: vitality.brandCyan, size: 28),
                    ),
                    const ClinicalStatusChip(
                      label: 'Verified Clinicians',
                      type: ClinicalChipType.normal,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.tabDoctors,
                  style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Text(
                  'Direct consultation channels, multidisciplinary care teams, and authenticated record consent management.',
                  style: textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.outline,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ClinicalCard(
            telemetryState: ClinicalTelemetryState.monitoring,
            child: Row(
              children: [
                Icon(Icons.shield_outlined, color: vitality.brandEmerald, size: 28),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Consent & Access Governance',
                        style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      Text(
                        'Granular cryptographic permissions for health record release.',
                        style: textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.outline,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
