import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:healthdastaan/features/phr/data/models/medication_request_model.dart';
import 'package:healthdastaan/features/phr/data/models/phr_meta_model.dart';
import 'package:healthdastaan/features/phr/data/phr_repository_impl.dart';
import 'package:healthdastaan/features/phr/domain/phr_repository.dart';

/// AsyncNotifier managing prescribed medications list and orders.
class MedicationsController extends AsyncNotifier<PhrPaginatedList<MedicationRequestModel>> {
  @override
  Future<PhrPaginatedList<MedicationRequestModel>> build() async {
    return _fetch();
  }

  Future<PhrPaginatedList<MedicationRequestModel>> _fetch({int page = 1}) {
    final repository = ref.read<PhrRepository>(phrRepositoryProvider);
    return repository.getMedicationRequests(page: page);
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_fetch);
  }

  Future<void> createMedicationRequest({
    required String code,
    required String codeDisplay,
    String? dosageText,
    String status = 'active',
  }) async {
    final repository = ref.read<PhrRepository>(phrRepositoryProvider);
    await repository.createMedicationRequest(
      code: code,
      codeDisplay: codeDisplay,
      dosageText: dosageText,
      status: status,
    );
    await refresh();
  }
}

/// Provider for [MedicationsController].
final medicationsControllerProvider =
    AsyncNotifierProvider<MedicationsController, PhrPaginatedList<MedicationRequestModel>>(
  MedicationsController.new,
);
