import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:healthdastaan/core/l10n/generated/app_localizations.dart';
import 'package:healthdastaan/features/appointments/application/appointments_controller.dart';
import 'package:healthdastaan/features/appointments/data/availability_requests_api.dart';
import 'package:healthdastaan/features/appointments/data/models/appointment_model.dart';
import 'package:healthdastaan/features/auth/application/auth_controller.dart';
import 'package:healthdastaan/features/auth/data/auth_repository_impl.dart';
import 'package:healthdastaan/features/auth/domain/auth_repository.dart';
import 'package:healthdastaan/features/auth/domain/auth_state.dart';
import 'package:healthdastaan/features/auth/domain/user_entity.dart';
import 'package:healthdastaan/features/doctor/presentation/doctor_home_tab.dart';
import 'package:healthdastaan/features/doctor/presentation/doctor_requests_tab.dart';
import 'package:mocktail/mocktail.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

class _FakeDoctorAppointmentsController extends DoctorAppointmentsController {
  @override
  Future<List<AppointmentModel>> build() async => const [];
}

class _TestAuthController extends AuthController {
  _TestAuthController(this._initial);
  final AuthState _initial;

  @override
  AuthState build() => _initial;
}

class _FakeAvailabilityRequestsApi extends Fake
    implements AvailabilityRequestsApi {
  @override
  Future<List<ConsultationRequestDto>> listDoctorConsultationRequests() async =>
      const [];

  @override
  Future<List<AppointmentRequestDto>> listDoctorAppointmentRequests() async =>
      const [];
}

void main() {
  testWidgets(
    'DoctorHomeTab displays Doctor mode badge, availability card, and Patient switch for dual-role user',
    (tester) async {
      final repo = _MockAuthRepository();
      const doctorUser = UserEntity(
        id: 'doc-1',
        fullNameApi: 'Dr. Ayesha Khan',
        email: 'ayesha@healthdastaan.local',
        roles: ['patient', 'practitioner'],
        activeRole: 'practitioner',
      );
      const patientUser = UserEntity(
        id: 'doc-1',
        fullNameApi: 'Dr. Ayesha Khan',
        email: 'ayesha@healthdastaan.local',
        roles: ['patient', 'practitioner'],
        activeRole: 'patient',
      );
      when(() => repo.switchRole(role: 'patient'))
          .thenAnswer((_) async => patientUser);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authRepositoryProvider.overrideWithValue(repo),
            authControllerProvider.overrideWith(
              () => _TestAuthController(const Authenticated(doctorUser)),
            ),
            doctorAppointmentsControllerProvider
                .overrideWith(_FakeDoctorAppointmentsController.new),
          ],
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: DoctorHomeTab(onSelectTab: (_) {}),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Doctor mode'), findsOneWidget);
      expect(find.text('Availability: Offline'), findsOneWidget);
      expect(find.text('Patient'), findsOneWidget);

      await tester.tap(find.text('Patient'));
      await tester.pumpAndSettle();

      verify(() => repo.switchRole(role: 'patient')).called(1);
    },
  );

  testWidgets('DoctorRequestsTab renders Instant and Time Requests tabs in Urdu RTL', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          availabilityRequestsApiProvider.overrideWithValue(
            _FakeAvailabilityRequestsApi(),
          ),
        ],
        child: const MaterialApp(
          locale: Locale('ur'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: DoctorRequestsTab(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('درخواستیں'), findsOneWidget);
    expect(find.text('فوری مشاورت'), findsOneWidget);
    expect(find.text('وقت کی درخواستیں'), findsOneWidget);
  });
}
