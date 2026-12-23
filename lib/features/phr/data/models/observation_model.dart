import 'package:flutter/foundation.dart';
import 'package:healthdastaan/features/phr/data/models/record_origin.dart';

double? _parseObservationNumber(Object? raw) {
  if (raw is num) return raw.toDouble();
  if (raw is String) return double.tryParse(raw.trim());
  return null;
}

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
    final valQuantity = json['valueQuantity'];
    final val =
        _parseObservationNumber(json['valueNumeric']) ??
        _parseObservationNumber(json['value_numeric']) ??
        _parseObservationNumber(json['value']) ??
        (valQuantity is Map<String, dynamic>
            ? _parseObservationNumber(valQuantity['value'])
            : null) ??
        0.0;

    final unitStr =
        json['unit']?.toString() ??
        (valQuantity is Map<String, dynamic>
            ? valQuantity['unit']?.toString()
            : null);

    return ObservationComponentModel(
      code: json['code']?.toString() ?? '',
      display:
          json['display']?.toString() ?? json['codeDisplay']?.toString() ?? '',
      value: val,
      unit: unitStr,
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
    this.origin = const RecordOrigin(),
    this.unitCode,
    this.valueNumeric,
    this.valueString,
    this.unit,
    this.effectiveTime,
    this.isActive = true,
    this.components = const [],
  });

  factory ObservationModel.fromJson(Map<String, dynamic> json) {
    var parsedComponents = <ObservationComponentModel>[];
    final rawComponents = json['components'] ?? json['component'];
    if (rawComponents is List) {
      parsedComponents = rawComponents
          .whereType<Map<String, dynamic>>()
          .map(ObservationComponentModel.fromJson)
          .toList();
    }

    final valQuantity = json['valueQuantity'];
    final valNum =
        _parseObservationNumber(json['valueNumeric']) ??
        _parseObservationNumber(json['value_numeric']) ??
        _parseObservationNumber(json['value']) ??
        (valQuantity is Map<String, dynamic>
            ? _parseObservationNumber(valQuantity['value'])
            : null);

    final unitStr =
        json['unit']?.toString() ??
        (valQuantity is Map<String, dynamic>
            ? valQuantity['unit']?.toString()
            : null);

    final codeDisp =
        json['codeDisplay']?.toString() ??
        json['display']?.toString() ??
        json['code_display']?.toString() ??
        json['name']?.toString() ??
        'Observation';

    final effTime =
        json['effectiveTime']?.toString() ??
        json['effectiveDateTime']?.toString() ??
        json['createdAt']?.toString();

    final categoryStr =
        json['category']?.toString() ??
        json['category_code']?.toString() ??
        json['categoryDisplay']?.toString() ??
        'vital_signs';

    return ObservationModel(
      origin: RecordOrigin.fromJson(json),
      unitCode: json['unitCode']?.toString(),
      id: json['id']?.toString() ?? '',
      category: categoryStr,
      code: json['code']?.toString() ?? '',
      codeDisplay: codeDisp,
      valueNumeric: valNum,
      valueString:
          json['valueString']?.toString() ?? json['valueText']?.toString(),
      unit: unitStr,
      effectiveTime: effTime,
      isActive: json['isActive'] as bool? ?? true,
      components: parsedComponents,
    );
  }

  final RecordOrigin origin;
  final String? unitCode;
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
