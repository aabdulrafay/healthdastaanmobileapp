import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:healthdastaan/app/theme/app_theme.dart';
import 'package:healthdastaan/core/l10n/generated/app_localizations.dart';
import 'package:healthdastaan/features/appointments/application/appointments_controller.dart';
import 'package:healthdastaan/features/appointments/data/availability_requests_api.dart';
import 'package:healthdastaan/features/appointments/data/models/appointment_model.dart';
import 'package:healthdastaan/features/auth/application/auth_controller.dart';
import 'package:healthdastaan/features/auth/data/auth_repository_impl.dart';
import 'package:healthdastaan/features/auth/domain/auth_repository.dart';
import 'package:healthdastaan/features/auth/domain/auth_state.dart';
import 'package:healthdastaan/features/auth/domain/user_entity.dart';
import 'package:healthdastaan/features/consent/application/shared_patients_controller.dart';
import 'package:healthdastaan/features/consent/data/models/shared_patient_model.dart';
import 'package:healthdastaan/features/doctor/presentation/doctor_home_tab.dart';
import 'package:healthdastaan/features/doctor/presentation/doctor_requests_tab.dart';
import 'package:healthdastaan/features/home/presentation/home_shell_screen.dart';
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
  String status = 'offline';
  @override
  Future<AvailabilityStatusDto> getMyAvailability() async =>
      AvailabilityStatusDto(status: status);
  @override
  Future<AvailabilityStatusDto> updateMyAvailability(String status) async {
    this.status = status;
    return AvailabilityStatusDto(status: status);
  }

  @override
  Future<List<ConsultationRequestDto>> listDoctorConsultationRequests() async =>
      const [];

  @override
  Future<List<AppointmentRequestDto>> listDoctorAppointmentRequests() async =>
      const [];
}

class _Patients extends SharedPatientsController {
  @override
  Future<List<SharedPatientModel>> build() async => const [];
}

void main() {
  for (final language in ['en', 'ur']) {
    for (final width in [360.0, 390.0]) {
      testWidgets('doctor tabs and availability at $width in $language', (
        tester,
      ) async {
        await tester.binding.setSurfaceSize(Size(width, 800));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        final locale = Locale(language);
        final copy = await AppLocalizations.delegate.load(locale);
        final api = _FakeAvailabilityRequestsApi();
        final router = GoRouter(
          routes: [
            StatefulShellRoute.indexedStack(
              builder: (_, _, shell) => HomeShellScreen(navigationShell: shell),
              branches: [
                StatefulShellBranch(
                  routes: [
                    GoRoute(path: '/', builder: (_, _) => const SizedBox()),
                  ],
                ),
              ],
            ),
            for (final path in ['/doctor/fees', '/doctor/schedule'])
              GoRoute(
                path: path,
                builder: (_, _) => Scaffold(body: Text(path)),
              ),
          ],
        );
        addTearDown(router.dispose);
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              authControllerProvider.overrideWith(
                () => _TestAuthController(
                  const Authenticated(
                    UserEntity(
                      id: 'doctor',
                      roles: ['practitioner'],
                      activeRole: 'practitioner',
                    ),
                  ),
                ),
              ),
              availabilityRequestsApiProvider.overrideWithValue(api),
              doctorAppointmentsControllerProvider.overrideWith(
                _FakeDoctorAppointmentsController.new,
              ),
              sharedPatientsControllerProvider.overrideWith(_Patients.new),
            ],
            child: MaterialApp.router(
              routerConfig: router,
              theme: AppTheme.lightTheme(locale: locale),
              locale: locale,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
            ),
          ),
        );
        await tester.pumpAndSettle();
        final bar = find.byType(NavigationBar);
        final toggle = find.descendant(
          of: find.byType(AppBar),
          matching: find.byType(Switch),
        );
        await tester.tap(toggle);
        await tester.pumpAndSettle();
        expect(api.status, 'online');
        final labels = [
          copy.tabHome,
          copy.uxRequests,
          copy.uxVisits,
          copy.uxPatients,
          copy.tabProfile,
        ];
        for (final i in [1, 2, 3, 4, 0]) {
          await tester.tap(
            find.descendant(of: bar, matching: find.text(labels[i])),
          );
          await tester.pumpAndSettle();
          expect(tester.widget<NavigationBar>(bar).selectedIndex, i);
          expect(tester.widget<Switch>(toggle).value, isTrue);
        }
        for (final entry in {
          copy.uxSchedule: '/doctor/schedule',
          copy.uxFees: '/doctor/fees',
        }.entries) {
          final shortcut = find.text(entry.key);
          await tester.scrollUntilVisible(
            shortcut,
            180,
            scrollable: find
                .descendant(
                  of: find.byType(DoctorHomeTab),
                  matching: find.byType(Scrollable),
                )
                .first,
          );
          await tester.pumpAndSettle();
          await tester.tap(shortcut);
          await tester.pumpAndSettle();
          expect(find.text(entry.value), findsOneWidget);
          router.pop();
          await tester.pumpAndSettle();
          expect(tester.widget<NavigationBar>(bar).selectedIndex, 0);
        }
        await tester.pumpWidget(const SizedBox());
      });
    }
  }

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
      when(
        () => repo.switchRole(role: 'patient'),
      ).thenAnswer((_) async => patientUser);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authRepositoryProvider.overrideWithValue(repo),
            availabilityRequestsApiProvider.overrideWithValue(
              _FakeAvailabilityRequestsApi(),
            ),
            authControllerProvider.overrideWith(
              () => _TestAuthController(const Authenticated(doctorUser)),
            ),
            doctorAppointmentsControllerProvider.overrideWith(
              _FakeDoctorAppointmentsController.new,
            ),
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

  testWidgets(
    'DoctorRequestsTab renders Instant and Time Requests tabs in Urdu RTL',
    (tester) async {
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
    },
  );
}
