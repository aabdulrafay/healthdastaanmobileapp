import 'package:flutter/material.dart';
import 'package:healthdastaan/app/theme/app_theme.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';
import 'package:healthdastaan/core/widgets/clinical_vitality_components.dart';
import 'package:healthdastaan/features/home/presentation/home_shell_screen.dart';

/// Mental Health tab styled with Clinical Vitality design system.
class MentalHealthTabScreen extends StatelessWidget {
  const MentalHealthTabScreen({super.key});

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
        title: Text(l10n.tabMentalHealth),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          ClinicalCard(
            telemetryState: ClinicalTelemetryState.monitoring,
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
                      child: Icon(Icons.psychology_rounded, color: vitality.brandCyan, size: 28),
                    ),
                    const ClinicalStatusChip(
                      label: 'AI Intelligence',
                      type: ClinicalChipType.review,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.tabMentalHealth,
                  style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Text(
                  'Continuous affective tracking, clinical screening surveys (PHQ-9 & GAD-7), and intelligent psychological trend detection.',
                  style: textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.outline,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const ClinicalVitalsTracker(
            label: 'Affective Wellness Index',
            value: '84',
            unit: '/ 100',
            progress: 0.84,
            icon: Icons.mood_rounded,
            statusText: 'Stable & Thriving',
          ),
        ],
      ),
    );
  }
}
