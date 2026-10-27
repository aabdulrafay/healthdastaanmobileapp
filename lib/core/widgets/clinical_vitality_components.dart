import 'package:flutter/material.dart';
import 'package:healthdastaan/app/theme/app_theme.dart';

enum ClinicalTelemetryState {
  cleared,
  monitoring,
  attention,
}

enum ClinicalChipType {
  normal,
  review,
  urgent,
}

/// A clinical card with rounded-lg (16px) corners and an optional 4px left-hand accent bar.
class ClinicalCard extends StatelessWidget {
  const ClinicalCard({
    required this.child,
    super.key,
    this.telemetryState,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
  });

  final Widget child;
  final ClinicalTelemetryState? telemetryState;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final vitality = context.vitality;
    final colorScheme = Theme.of(context).colorScheme;

    Color? accentColor;
    if (telemetryState != null) {
      switch (telemetryState!) {
        case ClinicalTelemetryState.cleared:
          accentColor = vitality.accentCleared;
        case ClinicalTelemetryState.monitoring:
          accentColor = vitality.accentMonitoring;
        case ClinicalTelemetryState.attention:
          accentColor = vitality.accentAttention;
      }
    }

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: vitality.cardBorder),
        boxShadow: [
          BoxShadow(
            color: vitality.brandPrimary.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (accentColor != null)
                  Container(
                    width: 4,
                    color: accentColor,
                  ),
                Expanded(
                  child: Padding(
                    padding: padding,
                    child: child,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Pill-shaped status badge matching the Clinical Vitality specification.
class ClinicalStatusChip extends StatelessWidget {
  const ClinicalStatusChip({
    required this.label,
    required this.type,
    super.key,
    this.icon,
  });

  final String label;
  final ClinicalChipType type;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final vitality = context.vitality;
    final textTheme = Theme.of(context).textTheme;

    late Color bg;
    late Color text;
    late Color border;

    switch (type) {
      case ClinicalChipType.normal:
        bg = vitality.statusClearedBg;
        text = vitality.statusClearedText;
        border = vitality.statusClearedBorder;
      case ClinicalChipType.review:
        bg = vitality.statusReviewBg;
        text = vitality.statusReviewText;
        border = vitality.statusReviewBorder;
      case ClinicalChipType.urgent:
        bg = vitality.statusUrgentBg;
        text = vitality.statusUrgentText;
        border = vitality.statusUrgentBorder;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(9999), // full pill
        border: border != Colors.transparent ? Border.all(color: border) : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: text),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              style: (textTheme.labelMedium ?? const TextStyle()).copyWith(
                color: text,
                fontWeight: FontWeight.w700,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

/// Vital telemetry meter with brand gradient and track styling.
/// Responsive and overflow-proof across all device widths.
class ClinicalVitalsTracker extends StatelessWidget {
  const ClinicalVitalsTracker({
    required this.label,
    required this.value,
    required this.unit,
    required this.progress,
    super.key,
    this.icon = Icons.monitor_heart_outlined,
    this.statusText = 'Normal',
    this.chipType = ClinicalChipType.normal,
  });

  final String label;
  final String value;
  final String unit;
  final double progress; // 0.0 to 1.0
  final IconData icon;
  final String statusText;
  final ClinicalChipType chipType;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final vitality = context.vitality;
    final colorScheme = Theme.of(context).colorScheme;

    return ClinicalCard(
      telemetryState: chipType == ClinicalChipType.urgent
          ? ClinicalTelemetryState.attention
          : chipType == ClinicalChipType.review
              ? ClinicalTelemetryState.monitoring
              : ClinicalTelemetryState.cleared,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 18, color: vitality.brandCyan),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: ClinicalStatusChip(
                  label: statusText,
                  type: chipType,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            label,
            style: textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Flexible(
                child: Text(
                  value,
                  style: textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: colorScheme.onSurface,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                unit,
                style: textTheme.labelSmall?.copyWith(
                  color: colorScheme.outline,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          // Gradient progress bar
          Container(
            height: 6,
            width: double.infinity,
            decoration: BoxDecoration(
              color: vitality.vitalsTrackBg,
              borderRadius: BorderRadius.circular(9999),
            ),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: progress.clamp(0.0, 1.0),
              child: Container(
                decoration: BoxDecoration(
                  gradient: vitality.brandGradient,
                  borderRadius: BorderRadius.circular(9999),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
