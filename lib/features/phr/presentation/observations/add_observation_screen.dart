import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:healthdastaan/app/theme/app_theme.dart';
import 'package:healthdastaan/core/error/app_exception.dart';
import 'package:healthdastaan/core/l10n/error_message.dart';
import 'package:healthdastaan/core/widgets/clinical_vitality_components.dart';
import 'package:healthdastaan/features/phr/application/observations_controller.dart';

/// Screen for recording new clinical vitals with reference guidance ranges.
class AddObservationScreen extends ConsumerStatefulWidget {
  const AddObservationScreen({super.key});

  @override
  ConsumerState<AddObservationScreen> createState() =>
      _AddObservationScreenState();
}

class _AddObservationScreenState extends ConsumerState<AddObservationScreen> {
  final _formKey = GlobalKey<FormState>();

  String _selectedVitalType = 'heart_rate';
  final _valueNumericController = TextEditingController();
  final _systolicController = TextEditingController();
  final _diastolicController = TextEditingController();
  String? _errorMessage;
  bool _isLoading = false;

  final Map<String, Map<String, String>> _vitalSpecs = {
    'heart_rate': {
      'code': '8867-4',
      'display': 'Heart rate',
      'category': 'vital_signs',
      'unit': 'bpm',
      'unitCode': '/min',
      'hint': 'e.g. 72',
      'referenceRange': 'Normal Resting: 60 - 100 bpm',
    },
    'blood_pressure': {
      'code': '85354-9',
      'display': 'Blood pressure (Systolic & Diastolic)',
      'category': 'vital_signs',
      'unit': 'mmHg',
      'unitCode': 'mm[Hg]',
      'hint': 'Systolic / Diastolic',
      'referenceRange': 'Normal Range: <120 / <80 mmHg',
    },
    'spo2': {
      'code': '59408-5',
      'display': 'Oxygen saturation (SpO2)',
      'category': 'vital_signs',
      'unit': '%',
      'unitCode': '%',
      'hint': 'e.g. 98',
      'referenceRange': 'Normal Range: 95% - 100%',
    },
    'body_temp': {
      'code': '8310-5',
      'display': 'Body temperature',
      'category': 'vital_signs',
      'unit': '°C',
      'unitCode': 'Cel',
      'hint': 'e.g. 37.0',
      'referenceRange': 'Normal Range: 36.1°C - 37.2°C',
    },
    'weight': {
      'code': '29463-7',
      'display': 'Weight',
      'category': 'vital_signs',
      'unit': 'kg',
      'unitCode': 'kg',
      'hint': 'e.g. 70',
      'referenceRange': '',
    },
    'height': {
      'code': '8302-2',
      'display': 'Height',
      'category': 'vital_signs',
      'unit': 'cm',
      'unitCode': 'cm',
      'hint': 'e.g. 170',
      'referenceRange': '',
    },
    'blood_glucose': {
      'code': '2339-0',
      'display': 'Blood glucose',
      'category': 'laboratory',
      'unit': 'mg/dL',
      'unitCode': 'mg/dL',
      'hint': 'e.g. 95',
      'referenceRange': 'Reference varies with meal timing',
    },
  };

  @override
  void dispose() {
    _valueNumericController.dispose();
    _systolicController.dispose();
    _diastolicController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    setState(() => _errorMessage = null);
    if (!_formKey.currentState!.validate()) return;

    final spec = _vitalSpecs[_selectedVitalType]!;
    final category = spec['category']!;
    final code = spec['code']!;
    final codeDisplay = spec['display']!;
    final unit = spec['unit']!;

    setState(() => _isLoading = true);

    try {
      if (_selectedVitalType == 'blood_pressure') {
        final sys = double.parse(_systolicController.text.trim());
        final dia = double.parse(_diastolicController.text.trim());

        await ref
            .read(observationsControllerProvider.notifier)
            .createObservation(
              category: category,
              code: code,
              codeSystem: 'http://loinc.org',
              unitCode: spec['unitCode'],
              codeDisplay: codeDisplay,
              unit: unit,
              components: [
                {
                  'code': '8480-6',
                  'display': 'Systolic',
                  'value': sys,
                  'unit': unit,
                  'unitCode': 'mm[Hg]',
                  'codeSystem': 'http://loinc.org',
                },
                {
                  'code': '8462-4',
                  'display': 'Diastolic',
                  'value': dia,
                  'unit': unit,
                  'unitCode': 'mm[Hg]',
                  'codeSystem': 'http://loinc.org',
                },
              ],
            );
      } else {
        final val = double.parse(_valueNumericController.text.trim());
        await ref
            .read(observationsControllerProvider.notifier)
            .createObservation(
              category: category,
              code: code,
              codeSystem: 'http://loinc.org',
              unitCode: spec['unitCode'],
              codeDisplay: codeDisplay,
              valueNumeric: val,
              unit: unit,
            );
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: Color(0xFF00875A),
            behavior: SnackBarBehavior.floating,
            content: Text('Vital sign reading recorded successfully!'),
          ),
        );
        context.pop();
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
    final vitality = context.vitality;
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final spec = _vitalSpecs[_selectedVitalType]!;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Log Vital Sign'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ClinicalCard(
                telemetryState: ClinicalTelemetryState.monitoring,
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Select Vital Sign Type',
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      isExpanded: true,
                      initialValue: _selectedVitalType,
                      decoration: InputDecoration(
                        prefixIcon: Icon(
                          Icons.monitor_heart_rounded,
                          color: vitality.brandCyan,
                        ),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'heart_rate',
                          child: Text('Heart Rate (bpm)'),
                        ),
                        DropdownMenuItem(
                          value: 'blood_pressure',
                          child: Text('Blood Pressure (mmHg)'),
                        ),
                        DropdownMenuItem(
                          value: 'spo2',
                          child: Text('Oxygen Saturation SpO2 (%)'),
                        ),
                        DropdownMenuItem(
                          value: 'body_temp',
                          child: Text('Body Temperature (°C)'),
                        ),
                        DropdownMenuItem(
                          value: 'blood_glucose',
                          child: Text('Blood Glucose (mg/dL)'),
                        ),
                        DropdownMenuItem(
                          value: 'weight',
                          child: Text('Weight (kg)'),
                        ),
                        DropdownMenuItem(
                          value: 'height',
                          child: Text('Height (cm)'),
                        ),
                      ],
                      onChanged: (val) {
                        if (val != null) {
                          setState(() => _selectedVitalType = val);
                        }
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              if (_errorMessage != null) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: colorScheme.errorContainer.withValues(alpha: 0.7),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    _errorMessage!,
                    style: textTheme.bodySmall?.copyWith(
                      color: colorScheme.onErrorContainer,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],

              ClinicalCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Measurement Input',
                          style: textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        ClinicalStatusChip(
                          label: spec['unit']!,
                          type: ClinicalChipType.normal,
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    if (spec['referenceRange']!.isNotEmpty)
                      Text(
                        spec['referenceRange']!,
                        style: textTheme.bodySmall?.copyWith(
                          color: vitality.brandCyan,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    const SizedBox(height: 16),

                    if (_selectedVitalType == 'blood_pressure') ...[
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _systolicController,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                              decoration: const InputDecoration(
                                labelText: 'Systolic *',
                                hintText: '120',
                                suffixText: 'mmHg',
                              ),
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) {
                                  return 'Required';
                                }
                                final n = double.tryParse(v.trim());
                                if (n == null || n < 40 || n > 250) {
                                  return 'Invalid';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: _diastolicController,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                              decoration: const InputDecoration(
                                labelText: 'Diastolic *',
                                hintText: '80',
                                suffixText: 'mmHg',
                              ),
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) {
                                  return 'Required';
                                }
                                final n = double.tryParse(v.trim());
                                if (n == null || n < 30 || n > 180) {
                                  return 'Invalid';
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                    ] else ...[
                      TextFormField(
                        controller: _valueNumericController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: InputDecoration(
                          labelText: 'Measurement Value *',
                          hintText: spec['hint'],
                          suffixText: spec['unit'],
                          prefixIcon: const Icon(Icons.speed_rounded),
                        ),
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) {
                            return 'Measurement value is required';
                          }
                          final n = double.tryParse(v.trim());
                          if (n == null) return 'Enter a valid numeric value';
                          return null;
                        },
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: _isLoading ? null : _handleSave,
                icon: const Icon(Icons.save_rounded),
                label: _isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text(
                        'Save Vital Reading',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
