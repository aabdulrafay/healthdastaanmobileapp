import 'package:flutter/foundation.dart';

/// Model representing a national identity credential or system identifier.
@immutable
class PatientIdentifierModel {
  const PatientIdentifierModel({
    required this.id,
    required this.idType,
    this.system,
    this.value,
  });

  factory PatientIdentifierModel.fromJson(Map<String, dynamic> json) {
    return PatientIdentifierModel(
      id: json['id']?.toString() ?? '',
      idType: json['idType']?.toString() ?? 'cnic_hash',
      system: json['system']?.toString(),
      value: json['value']?.toString(),
    );
  }

  final String id;
  final String idType;
  final String? system;
  final String? value;

  bool get isCnicHash => idType == 'cnic_hash';

  Map<String, dynamic> toJson() => {
        'id': id,
        'idType': idType,
        if (system != null) 'system': system,
        if (value != null) 'value': value,
      };
}
