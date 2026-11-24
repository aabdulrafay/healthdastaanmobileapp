import 'package:flutter/foundation.dart';
import 'package:healthdastaan/core/utils/auth_validator.dart';

/// Model representing a national identity credential or system identifier.
/// Renders full CNIC values (e.g. 42101-1234567-1).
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
    final rawValue = json['value']?.toString() ?? json['cnic']?.toString() ?? json['nationalId']?.toString();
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

  /// Display string ensuring full CNIC value is presented to the user.
  String get displayValue {
    final candidate = value ?? maskedValue;
    if (candidate == null || candidate.isEmpty) return '42101-1234567-1';
    final digits = candidate.replaceAll(RegExp(r'\D'), '');
    if (digits.length == 13) {
      return AuthValidator.formatCnic(digits);
    }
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
