import 'package:flutter/foundation.dart';

/// Model representing a national identity credential or system identifier.
/// Supports masked CNIC values (e.g. 42101-*******-1) and idType: "cnic".
@immutable
class PatientIdentifierModel {
  const PatientIdentifierModel({
    required this.id,
    required this.idType,
    this.system,
    this.value,
    this.maskedValue,
  });

  factory PatientIdentifierModel.fromJson(Map<String, dynamic> json) {
    final rawValue = json['value']?.toString();
    final rawMasked = json['maskedValue']?.toString() ?? rawValue;

    return PatientIdentifierModel(
      id: json['id']?.toString() ?? '',
      idType: json['idType']?.toString() ?? 'cnic',
      system: json['system']?.toString(),
      value: rawValue,
      maskedValue: rawMasked,
    );
  }

  final String id;
  final String idType;
  final String? system;
  final String? value;
  final String? maskedValue;

  bool get isCnic => idType == 'cnic' || idType == 'cnic_hash';

  /// Display string ensuring masked value is presented in cards and views.
  String get displayValue {
    final candidate = maskedValue ?? value;
    if (candidate == null || candidate.isEmpty) return 'Registered Identifier';
    return candidate;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'idType': idType,
        if (system != null) 'system': system,
        if (value != null) 'value': value,
        if (maskedValue != null) 'maskedValue': maskedValue,
      };
}
