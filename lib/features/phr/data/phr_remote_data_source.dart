import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:healthdastaan/core/error/app_exception.dart';
import 'package:healthdastaan/core/network/dio_client.dart';
import 'package:healthdastaan/core/network/error_mapper.dart';
import 'package:healthdastaan/features/phr/data/models/allergy_model.dart';
import 'package:healthdastaan/features/phr/data/models/condition_model.dart';
import 'package:healthdastaan/features/phr/data/models/document_reference_model.dart';
import 'package:healthdastaan/features/phr/data/models/medication_request_model.dart';
import 'package:healthdastaan/features/phr/data/models/observation_model.dart';
import 'package:healthdastaan/features/phr/data/models/patient_identifier_model.dart';
import 'package:healthdastaan/features/phr/data/models/patient_profile_model.dart';
import 'package:healthdastaan/features/phr/data/models/phr_meta_model.dart';

/// Contract for executing remote REST API requests against NestJS /v1/phr/* endpoints.
abstract class PhrRemoteDataSource {
  Future<PatientProfileModel> getPatientProfile();
  Future<PatientProfileModel> updatePatientProfile(Map<String, dynamic> body);
  Future<PatientIdentifierModel> addPatientIdentifier(Map<String, dynamic> body);

  Future<PhrPaginatedList<ObservationModel>> getObservations({
    String? category,
    String? code,
    int page = 1,
    int limit = 20,
  });
  Future<ObservationModel> createObservation(Map<String, dynamic> body);
  Future<ObservationModel> updateObservation(String id, Map<String, dynamic> body);

  Future<PhrPaginatedList<ConditionModel>> getConditions({
    String? clinicalStatus,
    int page = 1,
    int limit = 20,
  });
  Future<ConditionModel> createCondition(Map<String, dynamic> body);
  Future<ConditionModel> updateCondition(String id, Map<String, dynamic> body);

  Future<PhrPaginatedList<MedicationRequestModel>> getMedicationRequests({
    int page = 1,
    int limit = 20,
  });
  Future<MedicationRequestModel> createMedicationRequest(Map<String, dynamic> body);

  Future<PhrPaginatedList<AllergyModel>> getAllergies({
    int page = 1,
    int limit = 20,
  });
  Future<AllergyModel> createAllergy(Map<String, dynamic> body);

  Future<PhrPaginatedList<DocumentReferenceModel>> getDocuments({
    int page = 1,
    int limit = 20,
  });
  Future<DocumentReferenceModel> uploadDocument({
    required List<int> bytes,
    required String fileName,
    required String docType,
    String? description,
  });
}

class PhrRemoteDataSourceImpl implements PhrRemoteDataSource {
  PhrRemoteDataSourceImpl({required this.dio});

  final Dio dio;

  /// Helper unpacking envelope: { success: true, data: ..., meta: ... }
  Map<String, dynamic> _extractEnvelopeData(Response<Map<String, dynamic>> response) {
    final body = response.data;
    if (body == null) {
      throw const ApiException(message: 'Empty response returned from server.');
    }
    if (body['data'] is Map<String, dynamic>) {
      return body['data'] as Map<String, dynamic>;
    }
    return body;
  }

  @override
  Future<PatientProfileModel> getPatientProfile() async {
    try {
      final response = await dio.get<Map<String, dynamic>>('/phr/me');
      final data = _extractEnvelopeData(response);
      return PatientProfileModel.fromJson(data);
    } on DioException catch (e) {
      throw ErrorMapper.fromDioException(e);
    } on Object catch (e) {
      throw ErrorMapper.fromObject(e);
    }
  }

  @override
  Future<PatientProfileModel> updatePatientProfile(Map<String, dynamic> body) async {
    try {
      final response = await dio.patch<Map<String, dynamic>>('/phr/me', data: body);
      final data = _extractEnvelopeData(response);
      return PatientProfileModel.fromJson(data);
    } on DioException catch (e) {
      throw ErrorMapper.fromDioException(e);
    } on Object catch (e) {
      throw ErrorMapper.fromObject(e);
    }
  }

  @override
  Future<PatientIdentifierModel> addPatientIdentifier(Map<String, dynamic> body) async {
    try {
      final response = await dio.post<Map<String, dynamic>>('/phr/me/identifiers', data: body);
      final data = _extractEnvelopeData(response);
      return PatientIdentifierModel.fromJson(data);
    } on DioException catch (e) {
      throw ErrorMapper.fromDioException(e);
    } on Object catch (e) {
      throw ErrorMapper.fromObject(e);
    }
  }

  @override
  Future<PhrPaginatedList<ObservationModel>> getObservations({
    String? category,
    String? code,
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final query = <String, dynamic>{
        'page': page,
        'limit': limit,
        if (category != null && category.isNotEmpty) 'category': category,
        if (code != null && code.isNotEmpty) 'code': code,
      };
      final response = await dio.get<Map<String, dynamic>>('/phr/observations', queryParameters: query);
      final body = response.data ?? {};
      final dynamic envData = body.containsKey('data') ? body['data'] : body;

      var rawList = <dynamic>[];
      if (envData is List) {
        rawList = envData;
      } else if (envData is Map<String, dynamic> && envData['items'] is List) {
        rawList = envData['items'] as List;
      } else if (body['items'] is List) {
        rawList = body['items'] as List;
      } else if (body['data'] is List) {
        rawList = body['data'] as List;
      }

      final metaJson = envData is Map<String, dynamic> && envData['meta'] is Map<String, dynamic>
          ? envData['meta'] as Map<String, dynamic>
          : (body['meta'] is Map<String, dynamic> ? body['meta'] as Map<String, dynamic> : null);

      final meta = metaJson != null
          ? PhrMeta.fromJson(metaJson)
          : PhrMeta(page: page, limit: limit, total: rawList.length, totalPages: 1);

      final items = rawList
          .whereType<Map<String, dynamic>>()
          .map(ObservationModel.fromJson)
          .toList();

      return PhrPaginatedList(items: items, meta: meta);
    } on DioException catch (e) {
      throw ErrorMapper.fromDioException(e);
    } on Object catch (e) {
      throw ErrorMapper.fromObject(e);
    }
  }

  @override
  Future<ObservationModel> createObservation(Map<String, dynamic> body) async {
    try {
      final response = await dio.post<Map<String, dynamic>>('/phr/observations', data: body);
      final data = _extractEnvelopeData(response);
      return ObservationModel.fromJson(data);
    } on DioException catch (e) {
      throw ErrorMapper.fromDioException(e);
    } on Object catch (e) {
      throw ErrorMapper.fromObject(e);
    }
  }

  @override
  Future<ObservationModel> updateObservation(String id, Map<String, dynamic> body) async {
    try {
      final response = await dio.patch<Map<String, dynamic>>('/phr/observations/$id', data: body);
      final data = _extractEnvelopeData(response);
      return ObservationModel.fromJson(data);
    } on DioException catch (e) {
      throw ErrorMapper.fromDioException(e);
    } on Object catch (e) {
      throw ErrorMapper.fromObject(e);
    }
  }

  @override
  Future<PhrPaginatedList<ConditionModel>> getConditions({
    String? clinicalStatus,
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final query = <String, dynamic>{
        'page': page,
        'limit': limit,
        if (clinicalStatus != null && clinicalStatus.isNotEmpty) 'clinicalStatus': clinicalStatus,
      };
      final response = await dio.get<Map<String, dynamic>>('/phr/conditions', queryParameters: query);
      final body = response.data ?? {};
      final rawList = body['data'] is List ? (body['data'] as List) : <Map<String, dynamic>>[];
      final meta = body['meta'] is Map<String, dynamic>
          ? PhrMeta.fromJson(body['meta'] as Map<String, dynamic>)
          : PhrMeta(page: page, limit: limit, total: rawList.length, totalPages: 1);

      final items = rawList
          .whereType<Map<String, dynamic>>()
          .map(ConditionModel.fromJson)
          .toList();

      return PhrPaginatedList(items: items, meta: meta);
    } on DioException catch (e) {
      throw ErrorMapper.fromDioException(e);
    } on Object catch (e) {
      throw ErrorMapper.fromObject(e);
    }
  }

  @override
  Future<ConditionModel> createCondition(Map<String, dynamic> body) async {
    try {
      final response = await dio.post<Map<String, dynamic>>('/phr/conditions', data: body);
      final data = _extractEnvelopeData(response);
      return ConditionModel.fromJson(data);
    } on DioException catch (e) {
      throw ErrorMapper.fromDioException(e);
    } on Object catch (e) {
      throw ErrorMapper.fromObject(e);
    }
  }

  @override
  Future<ConditionModel> updateCondition(String id, Map<String, dynamic> body) async {
    try {
      final response = await dio.patch<Map<String, dynamic>>('/phr/conditions/$id', data: body);
      final data = _extractEnvelopeData(response);
      return ConditionModel.fromJson(data);
    } on DioException catch (e) {
      throw ErrorMapper.fromDioException(e);
    } on Object catch (e) {
      throw ErrorMapper.fromObject(e);
    }
  }

  @override
  Future<PhrPaginatedList<MedicationRequestModel>> getMedicationRequests({
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final query = <String, dynamic>{
        'page': page,
        'limit': limit,
      };
      final response = await dio.get<Map<String, dynamic>>('/phr/medication-requests', queryParameters: query);
      final body = response.data ?? {};
      final rawList = body['data'] is List ? (body['data'] as List) : <Map<String, dynamic>>[];
      final meta = body['meta'] is Map<String, dynamic>
          ? PhrMeta.fromJson(body['meta'] as Map<String, dynamic>)
          : PhrMeta(page: page, limit: limit, total: rawList.length, totalPages: 1);

      final items = rawList
          .whereType<Map<String, dynamic>>()
          .map(MedicationRequestModel.fromJson)
          .toList();

      return PhrPaginatedList(items: items, meta: meta);
    } on DioException catch (e) {
      throw ErrorMapper.fromDioException(e);
    } on Object catch (e) {
      throw ErrorMapper.fromObject(e);
    }
  }

  @override
  Future<MedicationRequestModel> createMedicationRequest(Map<String, dynamic> body) async {
    try {
      final response = await dio.post<Map<String, dynamic>>('/phr/medication-requests', data: body);
      final data = _extractEnvelopeData(response);
      return MedicationRequestModel.fromJson(data);
    } on DioException catch (e) {
      throw ErrorMapper.fromDioException(e);
    } on Object catch (e) {
      throw ErrorMapper.fromObject(e);
    }
  }

  @override
  Future<PhrPaginatedList<AllergyModel>> getAllergies({
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final query = <String, dynamic>{
        'page': page,
        'limit': limit,
      };
      final response = await dio.get<Map<String, dynamic>>('/phr/allergies', queryParameters: query);
      final body = response.data ?? {};
      final rawList = body['data'] is List ? (body['data'] as List) : <Map<String, dynamic>>[];
      final meta = body['meta'] is Map<String, dynamic>
          ? PhrMeta.fromJson(body['meta'] as Map<String, dynamic>)
          : PhrMeta(page: page, limit: limit, total: rawList.length, totalPages: 1);

      final items = rawList
          .whereType<Map<String, dynamic>>()
          .map(AllergyModel.fromJson)
          .toList();

      return PhrPaginatedList(items: items, meta: meta);
    } on DioException catch (e) {
      throw ErrorMapper.fromDioException(e);
    } on Object catch (e) {
      throw ErrorMapper.fromObject(e);
    }
  }

  @override
  Future<AllergyModel> createAllergy(Map<String, dynamic> body) async {
    try {
      final response = await dio.post<Map<String, dynamic>>('/phr/allergies', data: body);
      final data = _extractEnvelopeData(response);
      return AllergyModel.fromJson(data);
    } on DioException catch (e) {
      throw ErrorMapper.fromDioException(e);
    } on Object catch (e) {
      throw ErrorMapper.fromObject(e);
    }
  }

  @override
  Future<PhrPaginatedList<DocumentReferenceModel>> getDocuments({
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final query = <String, dynamic>{
        'page': page,
        'limit': limit,
      };
      final response = await dio.get<Map<String, dynamic>>('/phr/documents', queryParameters: query);
      final body = response.data ?? {};
      final rawList = body['data'] is List ? (body['data'] as List) : <Map<String, dynamic>>[];
      final meta = body['meta'] is Map<String, dynamic>
          ? PhrMeta.fromJson(body['meta'] as Map<String, dynamic>)
          : PhrMeta(page: page, limit: limit, total: rawList.length, totalPages: 1);

      final items = rawList
          .whereType<Map<String, dynamic>>()
          .map(DocumentReferenceModel.fromJson)
          .toList();

      return PhrPaginatedList(items: items, meta: meta);
    } on DioException catch (e) {
      throw ErrorMapper.fromDioException(e);
    } on Object catch (e) {
      throw ErrorMapper.fromObject(e);
    }
  }

  @override
  Future<DocumentReferenceModel> uploadDocument({
    required List<int> bytes,
    required String fileName,
    required String docType,
    String? description,
  }) async {
    try {
      final formData = FormData.fromMap({
        'docType': docType,
        if (description != null && description.isNotEmpty) 'description': description,
        'file': MultipartFile.fromBytes(
          bytes,
          filename: fileName,
        ),
      });

      final response = await dio.post<Map<String, dynamic>>(
        '/phr/documents',
        data: formData,
        options: Options(
          headers: {
            'Content-Type': 'multipart/form-data',
          },
        ),
      );
      final data = _extractEnvelopeData(response);
      return DocumentReferenceModel.fromJson(data);
    } on DioException catch (e) {
      throw ErrorMapper.fromDioException(e);
    } on Object catch (e) {
      throw ErrorMapper.fromObject(e);
    }
  }
}

/// Provider for [PhrRemoteDataSource].
final phrRemoteDataSourceProvider = Provider<PhrRemoteDataSource>((ref) {
  final dio = ref.watch(dioProvider);
  return PhrRemoteDataSourceImpl(dio: dio);
});
