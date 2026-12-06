import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:healthdastaan/app/theme/app_theme.dart';
import 'package:healthdastaan/core/error/app_exception.dart';
import 'package:healthdastaan/core/l10n/error_message.dart';
import 'package:healthdastaan/core/widgets/app_design_system_components.dart';
import 'package:healthdastaan/core/widgets/clinical_shimmer_loaders.dart';
import 'package:healthdastaan/core/widgets/clinical_vitality_components.dart';
import 'package:healthdastaan/features/phr/application/conditions_controller.dart';

/// Screen displaying conditions & diagnoses list with form to add new condition.
class ConditionsListScreen extends ConsumerStatefulWidget {
  const ConditionsListScreen({super.key});

  @override
  ConsumerState<ConditionsListScreen> createState() =>
      _ConditionsListScreenState();
}

class _ConditionsListScreenState extends ConsumerState<ConditionsListScreen> {
  final _formKey = GlobalKey<FormState>();
  final _codeController = TextEditingController(text: '73211009');
  final _codeDisplayController = TextEditingController();
  bool _isAdding = false;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _codeController.dispose();
    _codeDisplayController.dispose();
    super.dispose();
  }

  Future<void> _handleCreate() async {
    setState(() => _errorMessage = null);
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      await ref
          .read(conditionsControllerProvider.notifier)
          .createCondition(
            code: _codeController.text.trim(),
            codeDisplay: _codeDisplayController.text.trim(),
            onsetDate: DateTime.now().toIso8601String().substring(0, 10),
          );

      if (mounted) {
        setState(() {
          _isAdding = false;
          _codeDisplayController.clear();
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: Color(0xFF00875A),
            behavior: SnackBarBehavior.floating,
            content: Text('Clinical condition added successfully!'),
          ),
        );
      }
    } on AppException catch (e) {
      if (mounted) setState(() => _errorMessage = localizedError(context, e));
    } on Object catch (e) {
      if (mounted) setState(() => _errorMessage = localizedError(context, e));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final conditionsAsync = ref.watch(conditionsControllerProvider);
    final vitality = context.vitality;
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Conditions & Diagnoses'),
        actions: [
          IconButton(
            tooltip: _isAdding ? 'Close Form' : 'Add Condition',
            icon: Icon(_isAdding ? Icons.close_rounded : Icons.add_rounded),
            onPressed: () => setState(() => _isAdding = !_isAdding),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () =>
            ref.read(conditionsControllerProvider.notifier).refresh(),
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            if (_isAdding) ...[
              AppCard(
                telemetryState: ClinicalTelemetryState.monitoring,
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Record New Condition / Diagnosis',
                        style: textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (_errorMessage != null) ...[
                        Text(
                          _errorMessage!,
                          style: textTheme.bodySmall?.copyWith(
                            color: colorScheme.error,
                          ),
                        ),
                        const SizedBox(height: 8),
                      ],
                      TextFormField(
                        controller: _codeDisplayController,
                        decoration: const InputDecoration(
                          labelText: 'Condition Name / Diagnosis *',
                          hintText:
                              'e.g. Type 2 Diabetes Mellitus, Essential Hypertension',
                          prefixIcon: Icon(Icons.healing_rounded),
                        ),
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) {
                            return 'Condition name is required';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _codeController,
                        decoration: const InputDecoration(
                          labelText: 'SNOMED CT / ICD Code',
                          prefixIcon: Icon(Icons.numbers_rounded),
                        ),
                      ),
                      const SizedBox(height: 16),
                      AppPrimaryButton(
                        onPressed: _handleCreate,
                        isLoading: _isLoading,
                        label: 'Save Diagnosis Condition',
                        icon: Icons.check_rounded,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],

            conditionsAsync.when(
              loading: () => const ClinicalListShimmer(),
              error: (err, _) => AppErrorState(
                errorMessage: localizedError(context, err),
                onRetry: () =>
                    ref.read(conditionsControllerProvider.notifier).refresh(),
              ),
              data: (paginated) {
                if (paginated.items.isEmpty) {
                  return AppEmptyState(
                    title: 'No Diagnoses Recorded',
                    description:
                        'No active clinical conditions recorded in your health record.',
                    icon: Icons.healing_outlined,
                    actionLabel: 'Add Diagnosis',
                    onActionPressed: () => setState(() => _isAdding = true),
                  );
                }

                return Column(
                  children: paginated.items.map((cond) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: AppCard(
                        telemetryState: cond.isActive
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
                                cond.isActive
                                    ? Icons.warning_amber_rounded
                                    : Icons.check_circle_outline_rounded,
                                color: cond.isActive
                                    ? vitality.brandPrimary
                                    : vitality.brandEmerald,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    cond.codeDisplay,
                                    style: textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'SNOMED: ${cond.code} • Onset: ${cond.onsetDate ?? "N/A"}',
                                    style: textTheme.bodySmall?.copyWith(
                                      color: colorScheme.outline,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            AppStatusBadge(
                              label: cond.clinicalStatus.toUpperCase(),
                              type: cond.isActive
                                  ? ClinicalChipType.urgent
                                  : ClinicalChipType.normal,
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
