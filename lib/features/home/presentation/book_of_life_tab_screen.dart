import 'package:flutter/material.dart';
import 'package:healthdastaan/app/theme/app_theme.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';
import 'package:healthdastaan/core/widgets/clinical_vitality_components.dart';

/// Book of Life tab styled with Clinical Vitality design system.
class BookOfLifeTabScreen extends StatelessWidget {
  const BookOfLifeTabScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final vitality = context.vitality;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.tabBookOfLife),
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
                      child: Icon(Icons.auto_stories_outlined, color: vitality.brandCyan, size: 28),
                    ),
                    const ClinicalStatusChip(
                      label: 'Lifelong PHR',
                      type: ClinicalChipType.normal,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.tabBookOfLife,
                  style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Text(
                  'Unified longitudinal patient narrative, diagnostic histories, prescriptions, and verified discharge summaries.',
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
                Icon(Icons.timeline_rounded, color: vitality.brandPrimary, size: 28),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Continuous Health Timeline',
                        style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      Text(
                        'Auto-collated across all hospital consults & lab orders.',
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
