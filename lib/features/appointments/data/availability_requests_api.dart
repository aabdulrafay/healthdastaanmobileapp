import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:healthdastaan/core/network/dio_client.dart';
import 'package:healthdastaan/core/network/error_mapper.dart';

class AvailabilityStatusDto {
  const AvailabilityStatusDto({
    required this.status,
    this.lastHeartbeatAt,
    this.availabilityChangedAt,
    this.offlineReason,
    this.instantConsultationEnabled = true,
  });

  final String status;
  final DateTime? lastHeartbeatAt;
  final DateTime? availabilityChangedAt;
  final String? offlineReason;
  final bool instantConsultationEnabled;

  factory AvailabilityStatusDto.fromJson(Map<String, dynamic> json) {
    return AvailabilityStatusDto(
      status: json['status']?.toString() ?? 'offline',
      lastHeartbeatAt: json['lastHeartbeatAt'] != null
          ? DateTime.tryParse(json['lastHeartbeatAt'].toString())
          : null,
      availabilityChangedAt: json['availabilityChangedAt'] != null
          ? DateTime.tryParse(json['availabilityChangedAt'].toString())
          : null,
      offlineReason: json['offlineReason']?.toString(),
      instantConsultationEnabled:
          json['instantConsultationEnabled'] as bool? ?? true,
    );
  }
}

class AvailableDoctorDto {
  const AvailableDoctorDto({
    required this.practitionerId,
    required this.practitionerRoleId,
    required this.givenName,
    required this.familyName,
    required this.category,
    required this.serviceMode,
    required this.feeBand,
    required this.feeCurrency,
    this.currentFee,
    this.dayFee,
    this.nightFee,
    this.specializations = const [],
    this.languages = const [],
    this.organizationName,
    this.ratingAverage,
    this.ratingCount = 0,
  });

  final String practitionerId;
  final String practitionerRoleId;
  final String givenName;
  final String familyName;
  final String category;
  final String serviceMode;
  final String feeBand;
  final String feeCurrency;
  final double? currentFee;
  final double? dayFee;
  final double? nightFee;
  final List<String> specializations;
  final List<String> languages;
  final String? organizationName;
  final double? ratingAverage;
  final int ratingCount;

  String get fullName => 'Dr. $givenName $familyName'.trim();

  factory AvailableDoctorDto.fromJson(Map<String, dynamic> json) {
    return AvailableDoctorDto(
      practitionerId: json['practitionerId']?.toString() ?? '',
      practitionerRoleId: json['practitionerRoleId']?.toString() ?? '',
      givenName: json['givenName']?.toString() ?? '',
      familyName: json['familyName']?.toString() ?? '',
      category: json['category']?.toString() ?? '',
      serviceMode: json['serviceMode']?.toString() ?? 'online',
      feeBand: json['feeBand']?.toString() ?? 'day',
      feeCurrency: json['feeCurrency']?.toString() ?? 'PKR',
      currentFee: (json['currentFee'] as num?)?.toDouble(),
      dayFee: (json['dayFee'] as num?)?.toDouble(),
      nightFee: (json['nightFee'] as num?)?.toDouble(),
      specializations: (json['specializations'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      languages: (json['languages'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      organizationName: json['organizationName']?.toString(),
      ratingAverage: (json['ratingAverage'] as num?)?.toDouble(),
      ratingCount: (json['ratingCount'] as num?)?.toInt() ?? 0,
    );
  }
}

class ConsultationRequestDto {
  const ConsultationRequestDto({
    required this.id,
    required this.practitionerId,
    required this.patientId,
    required this.appointmentType,
    required this.feeAmount,
    required this.feeCurrency,
    required this.feeBand,
    required this.status,
    required this.expiresAt,
    this.reason,
    this.declineReason,
    this.appointmentId,
    this.jitsiLink,
    this.counterpartName,
  });

  final String id;
  final String practitionerId;
  final String patientId;
  final String appointmentType;
  final double feeAmount;
  final String feeCurrency;
  final String feeBand;
  final String status;
  final DateTime expiresAt;
  final String? reason;
  final String? declineReason;
  final String? appointmentId;
  final String? jitsiLink;
  final String? counterpartName;

  factory ConsultationRequestDto.fromJson(Map<String, dynamic> json) {
    final pat = json['patient'] as Map<String, dynamic>?;
    final prac = json['practitioner'] as Map<String, dynamic>?;
    final appt = json['appointment'] as Map<String, dynamic>?;
    String? name;
    if (pat != null) {
      name = '${pat['givenName'] ?? ''} ${pat['familyName'] ?? ''}'.trim();
    } else if (prac != null) {
      name = 'Dr. ${prac['givenName'] ?? ''} ${prac['familyName'] ?? ''}'
          .trim();
    }
    return ConsultationRequestDto(
      id: json['id']?.toString() ?? '',
      practitionerId: json['practitionerId']?.toString() ?? '',
      patientId: json['patientId']?.toString() ?? '',
      appointmentType: json['appointmentType']?.toString() ?? 'online',
      feeAmount: (json['feeAmount'] as num?)?.toDouble() ?? 0,
      feeCurrency: json['feeCurrency']?.toString() ?? 'PKR',
      feeBand: json['feeBand']?.toString() ?? 'day',
      status: json['status']?.toString() ?? 'requested',
      expiresAt:
          DateTime.tryParse(json['expiresAt']?.toString() ?? '') ??
          DateTime.now(),
      reason: json['reason']?.toString(),
      declineReason: json['declineReason']?.toString(),
      appointmentId: json['appointmentId']?.toString(),
      jitsiLink: appt?['jitsiLink']?.toString(),
      counterpartName: name,
    );
  }
}

class AppointmentRequestDto {
  const AppointmentRequestDto({
    required this.id,
    required this.practitionerId,
    required this.patientId,
    required this.appointmentType,
    required this.requestedStartTime,
    required this.feeAmount,
    required this.feeCurrency,
    required this.feeBand,
    required this.status,
    required this.expiresAt,
    this.proposedStartTime,
    this.reason,
    this.declineReason,
    this.appointmentId,
    this.counterpartName,
  });

  final String id;
  final String practitionerId;
  final String patientId;
  final String appointmentType;
  final DateTime requestedStartTime;
  final DateTime? proposedStartTime;
  final double feeAmount;
  final String feeCurrency;
  final String feeBand;
  final String status;
  final DateTime expiresAt;
  final String? reason;
  final String? declineReason;
  final String? appointmentId;
  final String? counterpartName;

  factory AppointmentRequestDto.fromJson(Map<String, dynamic> json) {
    final pat = json['patient'] as Map<String, dynamic>?;
    final prac = json['practitioner'] as Map<String, dynamic>?;
    String? name;
    if (pat != null) {
      name = '${pat['givenName'] ?? ''} ${pat['familyName'] ?? ''}'.trim();
    } else if (prac != null) {
      name = 'Dr. ${prac['givenName'] ?? ''} ${prac['familyName'] ?? ''}'
          .trim();
    }
    return AppointmentRequestDto(
      id: json['id']?.toString() ?? '',
      practitionerId: json['practitionerId']?.toString() ?? '',
      patientId: json['patientId']?.toString() ?? '',
      appointmentType: json['appointmentType']?.toString() ?? 'online',
      requestedStartTime:
          DateTime.tryParse(json['requestedStartTime']?.toString() ?? '') ??
          DateTime.now(),
      proposedStartTime: json['proposedStartTime'] != null
          ? DateTime.tryParse(json['proposedStartTime'].toString())
          : null,
      feeAmount: (json['feeAmount'] as num?)?.toDouble() ?? 0,
      feeCurrency: json['feeCurrency']?.toString() ?? 'PKR',
      feeBand: json['feeBand']?.toString() ?? 'day',
      status: json['status']?.toString() ?? 'pending_doctor',
      expiresAt:
          DateTime.tryParse(json['expiresAt']?.toString() ?? '') ??
          DateTime.now(),
      reason: json['reason']?.toString(),
      declineReason: json['declineReason']?.toString(),
      appointmentId: json['appointmentId']?.toString(),
      counterpartName: name,
    );
  }
}

class AvailabilityRequestsApi {
  AvailabilityRequestsApi(this._dio);

  final Dio _dio;

  Map<String, dynamic> _dataMap(dynamic raw) {
    if (raw is Map<String, dynamic>) {
      final inner = raw['data'];
      if (inner is Map<String, dynamic>) return inner;
      return raw;
    }
    return const {};
  }

  Future<AvailabilityStatusDto> getMyAvailability() async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        '/practitioners/me/availability',
      );
      return AvailabilityStatusDto.fromJson(_dataMap(res.data));
    } on DioException catch (e) {
      throw ErrorMapper.fromDioException(e);
    }
  }

  Future<AvailabilityStatusDto> updateMyAvailability(String status) async {
    try {
      final res = await _dio.patch<Map<String, dynamic>>(
        '/practitioners/me/availability',
        data: {'status': status},
      );
      return AvailabilityStatusDto.fromJson(_dataMap(res.data));
    } on DioException catch (e) {
      throw ErrorMapper.fromDioException(e);
    }
  }

  Future<AvailabilityStatusDto> sendHeartbeat() async {
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        '/practitioners/me/heartbeat',
      );
      return AvailabilityStatusDto.fromJson(_dataMap(res.data));
    } on DioException catch (e) {
      throw ErrorMapper.fromDioException(e);
    }
  }

  Future<List<AvailableDoctorDto>> listAvailableNow({
    String? category,
    String? serviceMode,
    String? q,
  }) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        '/directory/practitioners/available-now',
        queryParameters: {
          if (category != null && category.isNotEmpty) 'category': category,
          if (serviceMode != null && serviceMode.isNotEmpty)
            'serviceMode': serviceMode,
          if (q != null && q.isNotEmpty) 'q': q,
        },
      );
      final items = (_dataMap(res.data)['items'] as List<dynamic>? ?? []);
      return items
          .whereType<Map<String, dynamic>>()
          .map(AvailableDoctorDto.fromJson)
          .toList();
    } on DioException catch (e) {
      throw ErrorMapper.fromDioException(e);
    }
  }

  Future<ConsultationRequestDto> createConsultationRequest({
    required String practitionerId,
    String appointmentType = 'online',
    String? reason,
  }) async {
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        '/consultation-requests',
        data: {
          'practitionerId': practitionerId,
          'appointmentType': appointmentType,
          if (reason != null && reason.trim().isNotEmpty)
            'reason': reason.trim(),
        },
      );
      return ConsultationRequestDto.fromJson(_dataMap(res.data));
    } on DioException catch (e) {
      throw ErrorMapper.fromDioException(e);
    }
  }

  Future<List<ConsultationRequestDto>> listPatientConsultationRequests() async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        '/consultation-requests/me',
      );
      final items = (_dataMap(res.data)['items'] as List<dynamic>? ?? []);
      return items
          .whereType<Map<String, dynamic>>()
          .map(ConsultationRequestDto.fromJson)
          .toList();
    } on DioException catch (e) {
      throw ErrorMapper.fromDioException(e);
    }
  }

  Future<void> cancelConsultationRequest(String id) async {
    try {
      await _dio.post<Map<String, dynamic>>(
        '/consultation-requests/$id/cancel',
      );
    } on DioException catch (e) {
      throw ErrorMapper.fromDioException(e);
    }
  }

  Future<List<ConsultationRequestDto>> listDoctorConsultationRequests() async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        '/practitioners/me/consultation-requests',
      );
      final items = (_dataMap(res.data)['items'] as List<dynamic>? ?? []);
      return items
          .whereType<Map<String, dynamic>>()
          .map(ConsultationRequestDto.fromJson)
          .toList();
    } on DioException catch (e) {
      throw ErrorMapper.fromDioException(e);
    }
  }

  Future<Map<String, dynamic>> acceptConsultationRequest(String id) async {
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        '/practitioners/me/consultation-requests/$id/accept',
      );
      return _dataMap(res.data);
    } on DioException catch (e) {
      throw ErrorMapper.fromDioException(e);
    }
  }

  Future<void> declineConsultationRequest(String id, {String? reason}) async {
    try {
      await _dio.post<Map<String, dynamic>>(
        '/practitioners/me/consultation-requests/$id/decline',
        data: {if (reason != null && reason.isNotEmpty) 'reason': reason},
      );
    } on DioException catch (e) {
      throw ErrorMapper.fromDioException(e);
    }
  }

  Future<AppointmentRequestDto> createAppointmentRequest({
    required String practitionerId,
    required DateTime requestedStartTime,
    String appointmentType = 'online',
    String? reason,
  }) async {
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        '/appointment-requests',
        data: {
          'practitionerId': practitionerId,
          'requestedStartTime': requestedStartTime.toUtc().toIso8601String(),
          'appointmentType': appointmentType,
          if (reason != null && reason.trim().isNotEmpty)
            'reason': reason.trim(),
        },
      );
      return AppointmentRequestDto.fromJson(_dataMap(res.data));
    } on DioException catch (e) {
      throw ErrorMapper.fromDioException(e);
    }
  }

  Future<List<AppointmentRequestDto>> listPatientAppointmentRequests() async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        '/appointment-requests/me',
      );
      final items = (_dataMap(res.data)['items'] as List<dynamic>? ?? []);
      return items
          .whereType<Map<String, dynamic>>()
          .map(AppointmentRequestDto.fromJson)
          .toList();
    } on DioException catch (e) {
      throw ErrorMapper.fromDioException(e);
    }
  }

  Future<List<AppointmentRequestDto>> listDoctorAppointmentRequests() async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        '/practitioners/me/appointment-requests',
      );
      final items = (_dataMap(res.data)['items'] as List<dynamic>? ?? []);
      return items
          .whereType<Map<String, dynamic>>()
          .map(AppointmentRequestDto.fromJson)
          .toList();
    } on DioException catch (e) {
      throw ErrorMapper.fromDioException(e);
    }
  }

  Future<void> confirmAppointmentRequest(String id) async {
    try {
      await _dio.post<Map<String, dynamic>>(
        '/practitioners/me/appointment-requests/$id/confirm',
      );
    } on DioException catch (e) {
      throw ErrorMapper.fromDioException(e);
    }
  }

  Future<void> proposeAppointmentTime(
    String id,
    DateTime proposedStartTime, {
    String? reason,
  }) async {
    try {
      await _dio.post<Map<String, dynamic>>(
        '/practitioners/me/appointment-requests/$id/propose',
        data: {
          'proposedStartTime': proposedStartTime.toUtc().toIso8601String(),
          if (reason != null && reason.isNotEmpty) 'reason': reason,
        },
      );
    } on DioException catch (e) {
      throw ErrorMapper.fromDioException(e);
    }
  }

  Future<void> declineAppointmentRequest(String id, {String? reason}) async {
    try {
      await _dio.post<Map<String, dynamic>>(
        '/practitioners/me/appointment-requests/$id/decline',
        data: {if (reason != null && reason.isNotEmpty) 'reason': reason},
      );
    } on DioException catch (e) {
      throw ErrorMapper.fromDioException(e);
    }
  }

  Future<void> acceptProposedAppointmentTime(String id) async {
    try {
      await _dio.post<Map<String, dynamic>>(
        '/appointment-requests/$id/accept-proposal',
      );
    } on DioException catch (e) {
      throw ErrorMapper.fromDioException(e);
    }
  }

  Future<void> declineProposedAppointmentTime(String id) async {
    try {
      await _dio.post<Map<String, dynamic>>(
        '/appointment-requests/$id/decline-proposal',
      );
    } on DioException catch (e) {
      throw ErrorMapper.fromDioException(e);
    }
  }

  Future<void> cancelAppointmentRequest(String id) async {
    try {
      await _dio.post<Map<String, dynamic>>('/appointment-requests/$id/cancel');
    } on DioException catch (e) {
      throw ErrorMapper.fromDioException(e);
    }
  }
}

final availabilityRequestsApiProvider = Provider<AvailabilityRequestsApi>((
  ref,
) {
  return AvailabilityRequestsApi(ref.watch(dioProvider));
});
