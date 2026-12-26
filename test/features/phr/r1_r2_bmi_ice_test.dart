import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:healthdastaan/core/l10n/generated/app_localizations.dart';
import 'package:healthdastaan/core/network/dio_client.dart';
import 'package:healthdastaan/core/storage/secure_storage_service.dart';
import 'package:healthdastaan/features/phr/application/observations_controller.dart';
import 'package:healthdastaan/features/phr/data/models/observation_model.dart';
import 'package:healthdastaan/features/phr/data/models/phr_meta_model.dart';
import 'package:healthdastaan/features/phr/presentation/ice/emergency_ice_card_screen.dart';
import 'package:healthdastaan/features/phr/presentation/observations/add_observation_screen.dart';

class _InMemorySecureStorage implements SecureStorage {
  final Map<String, String> _store = {};

  @override
  Future<void> write({required String key, required String value}) async {
    _store[key] = value;
  }

  @override
  Future<String?> read({required String key}) async => _store[key];

  @override
  Future<void> delete({required String key}) async => _store.remove(key);

  @override
  Future<void> deleteAll() async => _store.clear();

  @override
  Future<bool> containsKey({required String key}) async =>
      _store.containsKey(key);
}

void main() {
  testWidgets('R1 BMI tile shows Add height when height is missing', (
    tester,
  ) async {
    final weightOnly = <String, ObservationModel>{
      '29463-7': const ObservationModel(
        id: 'obs-w',
        category: 'vital_signs',
        code: '29463-7',
        codeDisplay: 'Weight',
        valueNumeric: 70,
        unit: 'kg',
        effectiveTime: '2026-12-25T00:00:00.000Z',
      ),
    };

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          latestVitalsProvider.overrideWith((ref) async => weightOnly),
          observationsControllerProvider.overrideWith(
            _EmptyObservationsController.new,
          ),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: AddObservationScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('vital-tile-bmi')), findsOneWidget);
    expect(find.text('Add height'), findsAtLeastNWidgets(1));
  });

  testWidgets('R1 BMI tile calculates BMI and Normal category from weight & height', (
    tester,
  ) async {
    final vitals = <String, ObservationModel>{
      '29463-7': const ObservationModel(
        id: 'obs-w',
        category: 'vital_signs',
        code: '29463-7',
        codeDisplay: 'Weight',
        valueNumeric: 70,
        unit: 'kg',
        effectiveTime: '2026-12-25T00:00:00.000Z',
      ),
      '8302-2': const ObservationModel(
        id: 'obs-h',
        category: 'vital_signs',
        code: '8302-2',
        codeDisplay: 'Height',
        valueNumeric: 175,
        unit: 'cm',
        effectiveTime: '2026-12-25T00:00:00.000Z',
      ),
    };

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          latestVitalsProvider.overrideWith((ref) async => vitals),
          observationsControllerProvider.overrideWith(
            _EmptyObservationsController.new,
          ),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: AddObservationScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('22.9 kg/m² · Normal'), findsOneWidget);
  });

  testWidgets('R2 Emergency ICE card loads offline cached data when API fails', (
    tester,
  ) async {
    final storage = _InMemorySecureStorage();
    await storage.write(
      key: 'ice_card_cache_v1',
      value: jsonEncode({
        'patient': {'fullName': 'Test Patient', 'bloodType': 'O+'},
        'sectionConfig': {
          'bloodGroup': true,
          'allergies': true,
          'conditions': true,
          'medications': true,
          'contacts': true,
        },
        'allergies': [
          {'codeDisplay': 'Penicillin'},
        ],
        'conditions': [
          {'codeDisplay': 'Asthma'},
        ],
        'medications': [
          {'name': 'Salbutamol', 'dosage': '100mcg'},
        ],
        'contacts': [
          {
            'name': 'Ali Khan',
            'relationship': 'Brother',
            'phone': '0300-1234567',
          },
        ],
      }),
    );

    final failingDio = Dio()
      ..interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) => handler.reject(
            DioException(requestOptions: options, type: DioExceptionType.connectionError),
          ),
        ),
      );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          secureStorageProvider.overrideWithValue(storage),
          dioProvider.overrideWithValue(failingDio),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: EmergencyIceCardScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Test Patient'), findsOneWidget);
    expect(find.text('Blood Group: O+'), findsOneWidget);
    expect(find.text('• Penicillin'), findsOneWidget);
    expect(find.text('• Asthma'), findsOneWidget);
    expect(find.text('• Salbutamol (100mcg)'), findsOneWidget);
    expect(find.textContaining('Offline cached copy'), findsOneWidget);
  });
}

class _EmptyObservationsController extends ObservationsController {
  @override
  Future<PhrPaginatedList<ObservationModel>> build() async =>
      const PhrPaginatedList<ObservationModel>(
        items: [],
        meta: PhrMeta(page: 1, limit: 20, total: 0, totalPages: 1),
      );
}
