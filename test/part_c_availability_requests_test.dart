import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';
import 'package:healthdastaan/features/appointments/data/availability_requests_api.dart';
import 'package:healthdastaan/features/appointments/presentation/available_now_and_requests_sheets.dart';

class _FakeAvailabilityRequestsApi extends AvailabilityRequestsApi {
  _FakeAvailabilityRequestsApi() : super(Dio());

  bool cancelled = false;
  bool timeRequested = false;

  @override
  Future<List<AvailableDoctorDto>> listAvailableNow({
    String? category,
    String? serviceMode,
    String? q,
  }) async {
    return const [
      AvailableDoctorDto(
        practitionerId: 'prac-1',
        practitionerRoleId: 'role-1',
        givenName: 'Ayesha',
        familyName: 'Khan',
        category: 'Psychiatrist',
        serviceMode: 'both',
        feeBand: 'night',
        feeCurrency: 'PKR',
        currentFee: 3000,
        dayFee: 2500,
        nightFee: 3000,
      ),
    ];
  }

  @override
  Future<ConsultationRequestDto> createConsultationRequest({
    required String practitionerId,
    String appointmentType = 'online',
    String? reason,
  }) async {
    return ConsultationRequestDto(
      id: 'req-1',
      practitionerId: practitionerId,
      patientId: 'pat-1',
      appointmentType: appointmentType,
      feeAmount: 3000,
      feeCurrency: 'PKR',
      feeBand: 'night',
      status: 'requested',
      expiresAt: DateTime.now().add(const Duration(seconds: 60)),
    );
  }

  @override
  Future<void> cancelConsultationRequest(String id) async {
    cancelled = true;
  }

  @override
  Future<AppointmentRequestDto> createAppointmentRequest({
    required String practitionerId,
    required DateTime requestedStartTime,
    String appointmentType = 'online',
    String? reason,
  }) async {
    timeRequested = true;
    return AppointmentRequestDto(
      id: 'tr-1',
      practitionerId: practitionerId,
      patientId: 'pat-1',
      appointmentType: appointmentType,
      requestedStartTime: requestedStartTime,
      feeAmount: 2500,
      feeCurrency: 'PKR',
      feeBand: 'day',
      status: 'pending_doctor',
      expiresAt: DateTime.now().add(const Duration(hours: 12)),
    );
  }
}

Widget _wrap(Widget child, AvailabilityRequestsApi api) {
  return ProviderScope(
    overrides: [availabilityRequestsApiProvider.overrideWithValue(api)],
    child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: child),
    ),
  );
}

void main() {
  testWidgets('AvailableNowSection displays online doctor with Night rate', (
    tester,
  ) async {
    final api = _FakeAvailabilityRequestsApi();
    await tester.pumpWidget(_wrap(const AvailableNowSection(), api));
    await tester.pumpAndSettle();

    expect(find.text('Available now'), findsOneWidget);
    expect(find.text('Dr. Ayesha Khan'), findsOneWidget);
    expect(find.text('Online now'), findsOneWidget);
    expect(find.textContaining('Night rate'), findsOneWidget);
    expect(find.text('Request consultation now'), findsOneWidget);
  });

  testWidgets(
    'InstantConsultationRequestSheet shows fixed safety note and waiting state',
    (tester) async {
      final api = _FakeAvailabilityRequestsApi();
      const doc = AvailableDoctorDto(
        practitionerId: 'prac-1',
        practitionerRoleId: 'role-1',
        givenName: 'Ayesha',
        familyName: 'Khan',
        category: 'Psychiatrist',
        serviceMode: 'online',
        feeBand: 'day',
        feeCurrency: 'PKR',
        currentFee: 2500,
      );

      await tester.pumpWidget(
        _wrap(const InstantConsultationRequestSheet(doctor: doc), api),
      );
      await tester.pumpAndSettle();

      expect(
        find.textContaining('If you are in danger or thinking about harming yourself'),
        findsOneWidget,
      );
      await tester.tap(find.text('Send consultation request'));
      await tester.pump();

      expect(
        find.textContaining('Waiting for the doctor to confirm'),
        findsOneWidget,
      );
      await tester.tap(find.text('Cancel request'));
      await tester.pumpAndSettle();
      expect(api.cancelled, isTrue);
    },
  );

  testWidgets('RequestAppointmentTimeSheet submits slotless request', (
    tester,
  ) async {
    final api = _FakeAvailabilityRequestsApi();
    await tester.pumpWidget(
      _wrap(
        const RequestAppointmentTimeSheet(
          practitionerId: 'prac-1',
          doctorName: 'Dr. Ayesha Khan',
        ),
        api,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Send appointment request'));
    await tester.pumpAndSettle();
    expect(api.timeRequested, isTrue);
  });
}
