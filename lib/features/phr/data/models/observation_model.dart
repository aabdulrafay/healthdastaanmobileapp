import 'package:flutter/foundation.dart';

/// Single component value for compound observations (e.g. Systolic & Diastolic BP).
@immutable
class ObservationComponentModel {
  const ObservationComponentModel({
    required this.code,
    required this.display,
    required this.value,
    this.unit,
  });

  factory ObservationComponentModel.fromJson(Map<String, dynamic> json) {
    return ObservationComponentModel(
      code: json['code']?.toString() ?? '',
      display: json['display']?.toString() ?? '',
      value: (json['value'] as num?)?.toDouble() ?? 0.0,
      unit: json['unit']?.toString(),
    );
  }

  final String code;
  final String display;
  final double value;
  final String? unit;

  Map<String, dynamic> toJson() => {
        'code': code,
        'display': display,
        'value': value,
        if (unit != null) 'unit': unit,
      };
}

/// Clinical Observation model (Vitals & Lab findings) matching /v1/phr/observations.
@immutable
class ObservationModel {
  const ObservationModel({
    required this.id,
    required this.category,
    required this.code,
    required this.codeDisplay,
    this.valueNumeric,
    this.valueString,
    this.unit,
    this.effectiveTime,
    this.isActive = true,
    this.components = const [],
  });

  factory ObservationModel.fromJson(Map<String, dynamic> json) {
    var parsedComponents = <ObservationComponentModel>[];
    if (json['components'] is List) {
      parsedComponents = (json['components'] as List)
          .whereType<Map<String, dynamic>>()
          .map(ObservationComponentModel.fromJson)
          .toList();
    }

    return ObservationModel(
      id: json['id']?.toString() ?? '',
      category: json['category']?.toString() ?? 'vital_signs',
      code: json['code']?.toString() ?? '',
      codeDisplay: json['codeDisplay']?.toString() ?? 'Observation',
      valueNumeric: (json['valueNumeric'] as num?)?.toDouble(),
      valueString: json['valueString']?.toString(),
      unit: json['unit']?.toString(),
      effectiveTime: json['effectiveTime']?.toString(),
      isActive: json['isActive'] as bool? ?? true,
      components: parsedComponents,
    );
  }

  final String id;
  final String category;
  final String code;
  final String codeDisplay;
  final double? valueNumeric;
  final String? valueString;
  final String? unit;
  final String? effectiveTime;
  final bool isActive;
  final List<ObservationComponentModel> components;

  /// Formatted string value display for UI cards.
  String get formattedValue {
    if (components.isNotEmpty) {
      return components.map((c) => '${c.value.toInt()}').join(' / ');
    }
    if (valueNumeric != null) {
      // If integer value, show without trailing .0
      if (valueNumeric == valueNumeric!.roundToDouble()) {
        return '${valueNumeric!.toInt()}';
      }
      return valueNumeric!.toStringAsFixed(1);
    }
    if (valueString != null && valueString!.isNotEmpty) {
      return valueString!;
    }
    return 'N/A';
  }

  String get formattedUnit {
    if (components.isNotEmpty && components.first.unit != null) {
      return components.first.unit!;
    }
    return unit ?? '';
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'category': category,
        'code': code,
        'codeDisplay': codeDisplay,
        if (valueNumeric != null) 'valueNumeric': valueNumeric,
        if (valueString != null) 'valueString': valueString,
        if (unit != null) 'unit': unit,
        if (effectiveTime != null) 'effectiveTime': effectiveTime,
        'isActive': isActive,
        if (components.isNotEmpty)
          'components': components.map((c) => c.toJson()).toList(),
      };
}
