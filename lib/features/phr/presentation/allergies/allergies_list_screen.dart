import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:healthdastaan/app/theme/app_theme.dart';
import 'package:healthdastaan/core/l10n/error_message.dart';
import 'package:healthdastaan/core/widgets/app_design_system_components.dart';
import 'package:healthdastaan/core/widgets/clinical_shimmer_loaders.dart';
import 'package:healthdastaan/core/widgets/clinical_vitality_components.dart';
import 'package:healthdastaan/features/phr/application/allergies_controller.dart';

/// Screen displaying clinical allergy & intolerance records for the authenticated patient.
class AllergiesListScreen extends ConsumerWidget {
  const AllergiesListScreen({super.key});

  Future<void> _showAddAllergyDialog(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final formKey = GlobalKey<FormState>();
    final substanceCtrl = TextEditingController();
    final codeCtrl = TextEditingController(text: '91936005');
    final reactionCtrl = TextEditingController();
    var category = 'medication';
    var type = 'allergy';
    var criticality = 'high';
    var severity = 'moderate';

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Record Allergy / Intolerance'),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: substanceCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Substance (e.g. Penicillin)',
                    ),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: codeCtrl,
                    decoration: const InputDecoration(
                      labelText: 'SNOMED / Code',
                    ),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: category,
                    decoration: const InputDecoration(labelText: 'Category'),
                    items: const [
                      DropdownMenuItem(
                        value: 'medication',
                        child: Text('Medication'),
                      ),
                      DropdownMenuItem(value: 'food', child: Text('Food')),
                      DropdownMenuItem(
                        value: 'environment',
                        child: Text('Environment'),
                      ),
                      DropdownMenuItem(
                        value: 'biologic',
                        child: Text('Biologic'),
                      ),
                    ],
                    onChanged: (v) =>
                        setState(() => category = v ?? 'medication'),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: type,
                    decoration: const InputDecoration(labelText: 'Type'),
                    items: const [
                      DropdownMenuItem(
                        value: 'allergy',
                        child: Text('Allergy'),
                      ),
                      DropdownMenuItem(
                        value: 'intolerance',
                        child: Text('Intolerance'),
                      ),
                    ],
                    onChanged: (v) => setState(() => type = v ?? 'allergy'),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: criticality,
                    decoration: const InputDecoration(labelText: 'Criticality'),
                    items: const [
                      DropdownMenuItem(value: 'high', child: Text('High')),
                      DropdownMenuItem(value: 'low', child: Text('Low')),
                      DropdownMenuItem(
                        value: 'unable_to_assess',
                        child: Text('Unable to Assess'),
                      ),
                    ],
                    onChanged: (v) => setState(() => criticality = v ?? 'high'),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: severity,
                    decoration: const InputDecoration(labelText: 'Severity'),
                    items: const [
                      DropdownMenuItem(value: 'mild', child: Text('Mild')),
                      DropdownMenuItem(
                        value: 'moderate',
                        child: Text('Moderate'),
                      ),
                      DropdownMenuItem(value: 'severe', child: Text('Severe')),
                    ],
                    onChanged: (v) =>
                        setState(() => severity = v ?? 'moderate'),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: reactionCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Reaction (optional)',
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  Navigator.of(ctx).pop(true);
                }
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );

    if (saved == true) {
      await ref
          .read(allergiesControllerProvider.notifier)
          .createAllergy(
            substanceCode: codeCtrl.text.trim(),
            substanceDisplay: substanceCtrl.text.trim(),
            category: category,
            type: type,
            criticality: criticality,
            severity: severity,
            reaction: reactionCtrl.text.trim().isEmpty
                ? null
                : reactionCtrl.text.trim(),
          );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final allergiesAsync = ref.watch(allergiesControllerProvider);
    final vitality = context.vitality;
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Allergies & Intolerances'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddAllergyDialog(context, ref),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Allergy'),
      ),
      body: RefreshIndicator(
        onRefresh: () =>
            ref.read(allergiesControllerProvider.notifier).refresh(),
        child: allergiesAsync.when(
          loading: () => const ClinicalListShimmer(),
          error: (err, _) => ListView(
            padding: const EdgeInsets.all(20),
            children: [
              AppErrorState(
                errorMessage: localizedError(context, err),
                onRetry: () =>
                    ref.read(allergiesControllerProvider.notifier).refresh(),
              ),
            ],
          ),
          data: (paginated) {
            if (paginated.items.isEmpty) {
              return ListView(
                padding: const EdgeInsets.all(20),
                children: const [
                  AppEmptyState(
                    title: 'No Known Allergies',
                    description:
                        'No active clinical allergies or drug intolerances recorded.',
                    icon: Icons.check_circle_outline_rounded,
                  ),
                ],
              );
            }

            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: paginated.items.length,
              separatorBuilder: (ctx, i) => const SizedBox(height: 12),
              itemBuilder: (ctx, index) {
                final allergy = paginated.items[index];
                return AppCard(
                  telemetryState: allergy.isActive
                      ? ClinicalTelemetryState.attention
                      : ClinicalTelemetryState.cleared,
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: colorScheme.surfaceContainer,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          Icons.warning_amber_rounded,
                          color: vitality.brandAccent,
                          size: 26,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              allergy.substanceDisplay,
                              style: textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Severity: ${allergy.severity}',
                              style: textTheme.bodySmall?.copyWith(
                                color: colorScheme.outline,
                              ),
                            ),
                          ],
                        ),
                      ),
                      AppStatusBadge(
                        label: allergy.clinicalStatus.toUpperCase(),
                        type: allergy.isActive
                            ? ClinicalChipType.urgent
                            : ClinicalChipType.normal,
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
