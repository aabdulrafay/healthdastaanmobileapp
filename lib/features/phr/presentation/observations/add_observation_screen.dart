import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:healthdastaan/app/theme/app_theme.dart';
import 'package:healthdastaan/app/theme/design_tokens.dart';
import 'package:healthdastaan/core/error/app_exception.dart';
import 'package:healthdastaan/core/l10n/error_message.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';
import 'package:healthdastaan/core/utils/display_formats.dart';
import 'package:healthdastaan/core/utils/refinement_validation.dart';
import 'package:healthdastaan/core/widgets/app_form_components.dart';
import 'package:healthdastaan/core/widgets/clinical_vitality_components.dart';
import 'package:healthdastaan/features/home/presentation/book_timeline.dart';
import 'package:healthdastaan/features/phr/application/observations_controller.dart';
import 'package:healthdastaan/features/phr/data/models/observation_model.dart';

/// Screen for recording new clinical vitals with a tile grid and reference guidance ranges.
class AddObservationScreen extends ConsumerStatefulWidget {
  const AddObservationScreen({super.key, this.initialVitalType});

  final String? initialVitalType;

  @override
  ConsumerState<AddObservationScreen> createState() =>
      _AddObservationScreenState();
}

class _AddObservationScreenState extends ConsumerState<AddObservationScreen> {
  final _formKey = GlobalKey<FormState>();

  late String? _selectedVitalType = widget.initialVitalType;
  final _valueNumericController = TextEditingController();
  final _systolicController = TextEditingController();
  final _diastolicController = TextEditingController();
  DateTime _effectiveTime = DateTime.now();
  String? _errorMessage;
  String? _timeErrorMessage;
  bool _isLoading = false;

  static const List<String> _vitalOrder = [
    'blood_pressure',
    'heart_rate',
    'blood_glucose',
    'body_temp',
    'spo2',
    'weight',
    'height',
  ];

  final Map<String, Map<String, String>> _vitalSpecs = {
    'heart_rate': {
      'code': '8867-4',
      'display': 'Heart rate',
      'category': 'vital_signs',
      'unit': 'bpm',
      'unitCode': '/min',
      'example': '72',
    },
    'blood_pressure': {
      'code': '85354-9',
      'display': 'Blood pressure (Systolic & Diastolic)',
      'category': 'vital_signs',
      'unit': 'mmHg',
      'unitCode': 'mm[Hg]',
    },
    'spo2': {
      'code': '59408-5',
      'display': 'Oxygen saturation (SpO2)',
      'category': 'vital_signs',
      'unit': '%',
      'unitCode': '%',
      'example': '98',
    },
    'body_temp': {
      'code': '8310-5',
      'display': 'Body temperature',
      'category': 'vital_signs',
      'unit': '°C',
      'unitCode': 'Cel',
      'example': '37.0',
    },
    'weight': {
      'code': '29463-7',
      'display': 'Weight',
      'category': 'vital_signs',
      'unit': 'kg',
      'unitCode': 'kg',
      'example': '70',
    },
    'height': {
      'code': '8302-2',
      'display': 'Height',
      'category': 'vital_signs',
      'unit': 'cm',
      'unitCode': 'cm',
      'example': '170',
    },
    'blood_glucose': {
      'code': '2339-0',
      'display': 'Blood glucose',
      'category': 'laboratory',
      'unit': 'mg/dL',
      'unitCode': 'mg/dL',
      'example': '95',
    },
  };

  @override
  void dispose() {
    _valueNumericController.dispose();
    _systolicController.dispose();
    _diastolicController.dispose();
    super.dispose();
  }

  Future<void> _pickMeasurementTime() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _effectiveTime,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (pickedDate == null || !mounted) return;
    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_effectiveTime),
    );
    if (!mounted) return;
    final combined = DateTime(
      pickedDate.year,
      pickedDate.month,
      pickedDate.day,
      pickedTime?.hour ?? _effectiveTime.hour,
      pickedTime?.minute ?? _effectiveTime.minute,
    );
    setState(() {
      _effectiveTime = combined;
      _timeErrorMessage =
          RefinementValidation.measurementTime(
            combined,
            DateTime.now(),
            null,
          )
          ? null
          : localizedErrorCode(context, 'VITAL_MEASUREMENT_TIME_INVALID');
    });
  }

  Future<void> _handleSave() async {
    setState(() {
      _errorMessage = null;
      _timeErrorMessage = null;
    });
    if (!RefinementValidation.measurementTime(
      _effectiveTime,
      DateTime.now(),
      null,
    )) {
      setState(
        () => _timeErrorMessage = localizedErrorCode(
          context,
          'VITAL_MEASUREMENT_TIME_INVALID',
        ),
      );
      return;
    }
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
        if (!RefinementValidation.bloodPressure(sys, dia)) {
          setState(
            () => _errorMessage = localizedErrorCode(
              context,
              'BLOOD_PRESSURE_INVALID',
            ),
          );
          return;
        }

        await ref
            .read(observationsControllerProvider.notifier)
            .createObservation(
              category: category,
              code: code,
              codeSystem: 'http://loinc.org',
              unitCode: spec['unitCode'],
              codeDisplay: codeDisplay,
              unit: unit,
              effectiveTime: _effectiveTime.toUtc().toIso8601String(),
              components: [
                {
                  'code': '8480-6',
                  'display': 'Systolic',
                  'valueNumeric': sys,
                  'unit': unit,
                  'unitCode': 'mm[Hg]',
                  'codeSystem': 'http://loinc.org',
                },
                {
                  'code': '8462-4',
                  'display': 'Diastolic',
                  'valueNumeric': dia,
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
              effectiveTime: _effectiveTime.toUtc().toIso8601String(),
            );
      }

      if (mounted) {
        ref
          ..invalidate(patientTimelineProvider)
          ..invalidate(latestVitalsProvider);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: DesignTokens.paletteOf(context)['success'],
            behavior: SnackBarBehavior.floating,
            content: Text(
              context.l10n.mobileVitalSignReadingRecordedSuccessfully,
            ),
          ),
        );
        _valueNumericController.clear();
        _systolicController.clear();
        _diastolicController.clear();
        setState(() {
          _effectiveTime = DateTime.now();
          _selectedVitalType = null;
        });
      }
    } on AppException catch (e) {
      if (mounted) setState(() => _errorMessage = localizedError(context, e));
    } on Object catch (e) {
      if (mounted) setState(() => _errorMessage = localizedError(context, e));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String _vitalLabel(BuildContext context, String key) {
    final l10n = context.l10n;
    return switch (key) {
      'blood_pressure' => l10n.mobileBloodPressureMmhg,
      'heart_rate' => l10n.mobileHeartRateBpm,
      'blood_glucose' => l10n.mobileBloodGlucoseMgDl,
      'body_temp' => l10n.mobileBodyTemperatureC,
      'spo2' => l10n.mobileOxygenSaturationSpo2,
      'weight' => l10n.mobileWeightKg,
      'height' => l10n.mobileHeightCm,
      _ => key,
    };
  }

  IconData _vitalIcon(String key) => switch (key) {
    'blood_pressure' => Icons.favorite_rounded,
    'heart_rate' => Icons.monitor_heart_rounded,
    'blood_glucose' => Icons.bloodtype_rounded,
    'body_temp' => Icons.thermostat_rounded,
    'spo2' => Icons.air_rounded,
    'weight' => Icons.monitor_weight_rounded,
    'height' => Icons.height_rounded,
    _ => Icons.monitor_heart_rounded,
  };

  ObservationModel? _latestForVital(
    List<ObservationModel> items,
    String loincCode,
  ) {
    for (final item in items) {
      if (item.isActive && item.code == loincCode) return item;
    }
    return null;
  }

  String _formatLatestReading(ObservationModel obs, String unit) {
    if (obs.components.isNotEmpty) {
      final sys = obs.components
          .where((c) => c.code == '8480-6')
          .firstOrNull
          ?.value;
      final dia = obs.components
          .where((c) => c.code == '8462-4')
          .firstOrNull
          ?.value;
      if (sys != null && dia != null) {
        return '${sys.round()}/${dia.round()} $unit';
      }
    }
    if (obs.valueNumeric != null) {
      final numVal = obs.valueNumeric!;
      final formatted = numVal == numVal.roundToDouble()
          ? numVal.round().toString()
          : numVal.toStringAsFixed(1);
      return '$formatted $unit';
    }
    if (obs.valueString != null && obs.valueString!.isNotEmpty) {
      return obs.valueString!;
    }
    return '';
  }

  Widget _buildBmiSummaryCard(
    BuildContext context,
    Map<String, ObservationModel> latestMap,
    List<ObservationModel> fallbackItems,
  ) {
    final isUr = Localizations.localeOf(context).languageCode == 'ur';
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final weightObs = latestMap['29463-7'] ?? _latestForVital(fallbackItems, '29463-7');
    final heightObs = latestMap['8302-2'] ?? _latestForVital(fallbackItems, '8302-2');
    final weightKg = weightObs?.valueNumeric;
    final heightCm = heightObs?.valueNumeric;

    double? bmi;
    var category = '';
    if (weightKg != null && weightKg > 0 && heightCm != null && heightCm > 0) {
      final heightM = heightCm / 100.0;
      bmi = weightKg / (heightM * heightM);
      if (bmi < 18.5) {
        category = isUr ? 'کم وزن' : 'Underweight';
      } else if (bmi < 25) {
        category = isUr ? 'نارمل' : 'Normal';
      } else if (bmi < 30) {
        category = isUr ? 'زیادہ وزن' : 'Overweight';
      } else {
        category = isUr ? 'موٹاپا' : 'Obese';
      }
    }

    return Semantics(
      label: isUr ? 'باڈی ماس انڈیکس (BMI)' : 'Body Mass Index (BMI)',
      child: Card(
        key: const ValueKey('vital-tile-bmi'),
        elevation: 0,
        margin: EdgeInsets.zero,
        color: colorScheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DesignTokens.radiusLarge),
          side: BorderSide(color: colorScheme.outlineVariant),
        ),
        child: Padding(
          padding: const EdgeInsets.all(DesignTokens.space12),
          child: Row(
            children: [
              Icon(
                Icons.calculate_outlined,
                color: context.vitality.brandCyan,
                size: 24,
              ),
              const SizedBox(width: DesignTokens.space12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isUr ? 'BMI (خودکار حساب)' : 'BMI (Calculated)',
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: DesignTokens.space4),
                    if (bmi != null)
                      Text(
                        '${bmi.toStringAsFixed(1)} kg/m² · $category',
                        style: textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      )
                    else if (heightCm == null)
                      Text(
                        isUr ? 'قد شامل کریں' : 'Add height',
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      )
                    else
                      Text(
                        isUr ? 'وزن شامل کریں' : 'Add weight',
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
              if (bmi == null)
                TextButton(
                  style: TextButton.styleFrom(
                    minimumSize: const Size.square(DesignTokens.touchTarget),
                  ),
                  onPressed: () {
                    setState(() {
                      _errorMessage = null;
                      _selectedVitalType = heightCm == null ? 'height' : 'weight';
                    });
                  },
                  child: Text(
                    heightCm == null
                        ? (isUr ? 'قد شامل کریں' : 'Add height')
                        : (isUr ? 'وزن شامل کریں' : 'Add weight'),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildVitalGrid(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final vitality = context.vitality;
    final latestAsync = ref.watch(latestVitalsProvider);
    final observationsAsync = ref.watch(observationsControllerProvider);
    final latestMap =
        latestAsync.asData?.value ?? const <String, ObservationModel>{};
    final fallbackItems =
        observationsAsync.asData?.value.items ?? const <ObservationModel>[];
    final isInitialLoading =
        latestAsync.isLoading && latestMap.isEmpty && fallbackItems.isEmpty;
    final loadError =
        latestAsync.hasError && latestMap.isEmpty && fallbackItems.isEmpty
        ? latestAsync.error
        : null;

    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth >= 600 ? 3 : 2;
        return SingleChildScrollView(
          padding: const EdgeInsets.all(DesignTokens.space16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.mobileChooseVitalToLog,
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (isInitialLoading) ...[
                const SizedBox(height: DesignTokens.space8),
                const LinearProgressIndicator(),
              ],
              if (loadError != null) ...[
                const SizedBox(height: DesignTokens.space12),
                Card(
                  color: colorScheme.errorContainer.withValues(alpha: 0.7),
                  child: Padding(
                    padding: const EdgeInsets.all(DesignTokens.space12),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            localizedError(context, loadError),
                            style: textTheme.bodySmall?.copyWith(
                              color: colorScheme.onErrorContainer,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            ref.invalidate(latestVitalsProvider);
                            unawaited(
                              ref
                                  .read(observationsControllerProvider.notifier)
                                  .refresh(),
                            );
                          },
                          child: Text(l10n.retry),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: DesignTokens.space12),
              _buildBmiSummaryCard(context, latestMap, fallbackItems),
              const SizedBox(height: DesignTokens.space12),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  crossAxisSpacing: DesignTokens.space12,
                  mainAxisSpacing: DesignTokens.space12,
                  mainAxisExtent:
                      Localizations.localeOf(context).languageCode == 'ur'
                      ? 264
                      : 232,
                ),
                itemCount: _vitalOrder.length,
                itemBuilder: (context, index) {
                  final key = _vitalOrder[index];
                  final spec = _vitalSpecs[key]!;
                  final title = _vitalLabel(context, key);
                  final unit = spec['unit']!;
                  final loincCode = spec['code']!;
                  final latest =
                      latestMap[loincCode] ??
                      _latestForVital(fallbackItems, loincCode);
                  final readingValue = latest == null
                      ? ''
                      : _formatLatestReading(latest, unit);
                  final dateText = latest?.effectiveTime == null
                      ? ''
                      : DisplayFormats.date(
                          latest!.effectiveTime,
                          Localizations.localeOf(context).languageCode,
                        );
                  final readingText = readingValue.isNotEmpty
                      ? (dateText.isNotEmpty
                            ? '$readingValue · $dateText'
                            : readingValue)
                      : l10n.mobileNoReadingYet;

                  return Semantics(
                    button: true,
                    label: '$title, $unit, $readingText',
                    child: Card(
                      elevation: 0,
                      margin: EdgeInsets.zero,
                      color: colorScheme.surfaceContainerLow,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          DesignTokens.radiusLarge,
                        ),
                        side: BorderSide(color: colorScheme.outlineVariant),
                      ),
                      child: InkWell(
                        key: ValueKey('vital-tile-$key'),
                        borderRadius: BorderRadius.circular(
                          DesignTokens.radiusLarge,
                        ),
                        onTap: () {
                          setState(() {
                            _errorMessage = null;
                            _selectedVitalType = key;
                          });
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(DesignTokens.space12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    _vitalIcon(key),
                                    color: vitality.brandCyan,
                                    size: 22,
                                  ),
                                  const SizedBox(width: DesignTokens.space8),
                                  Flexible(
                                    child: Text(
                                      unit,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: textTheme.labelSmall?.copyWith(
                                        color: colorScheme.onSurfaceVariant,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: DesignTokens.space8),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: AlignmentDirectional.centerStart,
                                child: Text(
                                  title,
                                  maxLines: 1,
                                  style: textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: colorScheme.onSurface,
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Align(
                                  alignment: AlignmentDirectional.bottomStart,
                                  child: Text(
                                    readingText,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: textTheme.bodySmall?.copyWith(
                                      color: readingValue.isNotEmpty
                                          ? colorScheme.onSurface
                                          : colorScheme.onSurfaceVariant,
                                      fontWeight: readingValue.isNotEmpty
                                          ? FontWeight.w600
                                          : FontWeight.w400,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: DesignTokens.space4),
                              SizedBox(
                                height: DesignTokens.touchTarget,
                                child: TextButton(
                                  style: TextButton.styleFrom(
                                    padding: EdgeInsets.zero,
                                    minimumSize: const Size.square(
                                      DesignTokens.touchTarget,
                                    ),
                                    alignment: AlignmentDirectional.centerStart,
                                  ),
                                  onPressed: () {
                                    if (GoRouter.maybeOf(context) != null) {
                                      unawaited(
                                        context.push('/phr/observations'),
                                      );
                                    }
                                  },
                                  child: Text(l10n.mobileViewTrend),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final selectedKey = _selectedVitalType;
    if (selectedKey == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.addVital)),
        body: _buildVitalGrid(context),
      );
    }

    final reference = switch (selectedKey) {
      'heart_rate' => l10n.referenceHeartRate,
      'blood_pressure' => l10n.referenceBloodPressure,
      'spo2' => l10n.referenceOxygen,
      'body_temp' => l10n.referenceTemperature,
      'blood_glucose' => l10n.referenceBloodGlucose,
      _ => null,
    };
    final vitality = context.vitality;
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final spec = _vitalSpecs[selectedKey]!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.addVital),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(DesignTokens.space20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ClinicalCard(
                child: Row(
                  children: [
                    Icon(_vitalIcon(selectedKey), color: vitality.brandCyan),
                    const SizedBox(width: DesignTokens.space12),
                    Expanded(
                      child: Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: DesignTokens.space8,
                        runSpacing: DesignTokens.space4,
                        children: [
                          Text(
                            _vitalLabel(context, selectedKey),
                            style: textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          TextButton(
                            onPressed: () => setState(() {
                              _errorMessage = null;
                              _selectedVitalType = null;
                            }),
                            child: Text(l10n.mobileChangeVital),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: DesignTokens.space16),

              if (_errorMessage != null) ...[
                Container(
                  padding: const EdgeInsets.all(DesignTokens.space12),
                  decoration: BoxDecoration(
                    color: colorScheme.errorContainer.withValues(alpha: 0.7),
                    borderRadius: BorderRadius.circular(
                      DesignTokens.radiusMedium,
                    ),
                  ),
                  child: Text(
                    _errorMessage!,
                    style: textTheme.bodySmall?.copyWith(
                      color: colorScheme.onErrorContainer,
                    ),
                  ),
                ),
                const SizedBox(height: DesignTokens.space16),
              ],

              ClinicalCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            context.l10n.mobileMeasurementInput,
                            style: textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: DesignTokens.space8),
                        ClinicalStatusChip(
                          label: spec['unit']!,
                          type: ClinicalChipType.normal,
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    if (reference != null)
                      Text(
                        reference,
                        style: textTheme.bodySmall?.copyWith(
                          color: vitality.brandCyan,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    const SizedBox(height: DesignTokens.space16),

                    if (_selectedVitalType == 'blood_pressure') ...[
                      Row(
                        children: [
                          Expanded(
                            child: AppTextField(
                              controller: _systolicController,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                              decoration: InputDecoration(
                                labelText: context.l10n.mobileSystolicRequired,
                                hintText: '120',
                                suffixText: 'mmHg',
                              ),
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) {
                                  return localizedErrorCode(
                                    context,
                                    'VITAL_VALUE_OUT_OF_RANGE',
                                  );
                                }
                                final n = double.tryParse(v.trim());
                                if (!RefinementValidation.vital(
                                  '8480-6',
                                  n,
                                  'mm[Hg]',
                                )) {
                                  return localizedErrorCode(
                                    context,
                                    'VITAL_VALUE_OUT_OF_RANGE',
                                  );
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: DesignTokens.space12),
                          Expanded(
                            child: AppTextField(
                              controller: _diastolicController,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                              decoration: InputDecoration(
                                labelText: context.l10n.mobileDiastolicRequired,
                                hintText: '80',
                                suffixText: 'mmHg',
                              ),
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) {
                                  return localizedErrorCode(
                                    context,
                                    'VITAL_VALUE_OUT_OF_RANGE',
                                  );
                                }
                                final n = double.tryParse(v.trim());
                                if (!RefinementValidation.vital(
                                  '8462-4',
                                  n,
                                  'mm[Hg]',
                                )) {
                                  return localizedErrorCode(
                                    context,
                                    'VITAL_VALUE_OUT_OF_RANGE',
                                  );
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                    ] else ...[
                      AppTextField(
                        controller: _valueNumericController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          labelText:
                              context.l10n.mobileMeasurementValueRequired,
                          hintText: switch (spec['example']) {
                            final String example => l10n.exampleIdentifier(
                              example,
                            ),
                            _ => null,
                          },
                          suffixText: spec['unit'],
                          prefixIcon: const Icon(Icons.speed_rounded),
                        ),
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) {
                            return context
                                .l10n
                                .mobileMeasurementValueIsRequired;
                          }
                          final n = double.tryParse(v.trim());
                          if (!RefinementValidation.vital(
                            spec['code']!,
                            n,
                            spec['unitCode']!,
                          )) {
                            return localizedErrorCode(
                              context,
                              'VITAL_VALUE_OUT_OF_RANGE',
                            );
                          }
                          return null;
                        },
                      ),
                    ],
                    const SizedBox(height: DesignTokens.space12),
                    Builder(
                      builder: (context) {
                        var unusual = false;
                        if (selectedKey == 'blood_pressure') {
                          final sys = double.tryParse(
                            _systolicController.text.trim(),
                          );
                          final dia = double.tryParse(
                            _diastolicController.text.trim(),
                          );
                          unusual =
                              (sys != null &&
                                  RefinementValidation.vital(
                                    '8480-6',
                                    sys,
                                    'mm[Hg]',
                                  ) &&
                                  RefinementValidation.isUnusualVital(
                                    '8480-6',
                                    sys,
                                    'mm[Hg]',
                                  )) ||
                              (dia != null &&
                                  RefinementValidation.vital(
                                    '8462-4',
                                    dia,
                                    'mm[Hg]',
                                  ) &&
                                  RefinementValidation.isUnusualVital(
                                    '8462-4',
                                    dia,
                                    'mm[Hg]',
                                  ));
                        } else {
                          final val = double.tryParse(
                            _valueNumericController.text.trim(),
                          );
                          unusual =
                              val != null &&
                              RefinementValidation.vital(
                                spec['code']!,
                                val,
                                spec['unitCode']!,
                              ) &&
                              RefinementValidation.isUnusualVital(
                                spec['code']!,
                                val,
                                spec['unitCode']!,
                              );
                        }
                        if (!unusual) return const SizedBox.shrink();
                        return Padding(
                          padding: const EdgeInsets.only(
                            bottom: DesignTokens.space12,
                          ),
                          child: Container(
                            padding: const EdgeInsets.all(DesignTokens.space12),
                            decoration: BoxDecoration(
                              color: DesignTokens.paletteOf(
                                context,
                              )['warning']!.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(
                                DesignTokens.radiusMedium,
                              ),
                            ),
                            child: Text(
                              reference ?? l10n.mobileMeasurementInput,
                              style: textTheme.bodySmall?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                    OutlinedButton.icon(
                      onPressed: _pickMeasurementTime,
                      icon: const Icon(Icons.schedule_rounded),
                      label: Text(
                        DisplayFormats.pakistanDateTime(
                          _effectiveTime,
                          Localizations.localeOf(context).languageCode,
                        ),
                      ),
                    ),
                    if (_timeErrorMessage != null)
                      Padding(
                        padding: const EdgeInsets.only(
                          top: DesignTokens.space4,
                        ),
                        child: Text(
                          _timeErrorMessage!,
                          style: textTheme.bodySmall?.copyWith(
                            color: colorScheme.error,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: DesignTokens.space24),
              ElevatedButton.icon(
                onPressed: _isLoading ? null : _handleSave,
                icon: const Icon(Icons.save_rounded),
                label: _isLoading
                    ? SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Theme.of(context).colorScheme.onPrimary,
                        ),
                      )
                    : Text(
                        context.l10n.mobileSaveVitalReading,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
