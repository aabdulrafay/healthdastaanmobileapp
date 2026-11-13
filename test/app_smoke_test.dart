import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:healthdastaan/app/app.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';
import 'package:healthdastaan/features/auth/application/auth_controller.dart';
import 'package:healthdastaan/features/auth/domain/auth_state.dart';
import 'package:healthdastaan/features/auth/domain/user_entity.dart';
import 'package:healthdastaan/features/phr/data/models/patient_profile_model.dart';
import 'package:healthdastaan/features/phr/data/models/phr_meta_model.dart';
import 'package:healthdastaan/features/phr/data/phr_repository_impl.dart';
import 'package:healthdastaan/features/phr/domain/phr_repository.dart';
import 'package:mocktail/mocktail.dart';

class MockPhrRepository extends Mock implements PhrRepository {}

class FakeAuthController extends AuthController {
  @override
  AuthState build() => const Authenticated(
        UserEntity(
          id: 'u-test',
          email: 'test@example.com',
          givenName: 'Test',
          familyName: 'Patient',
        ),
      );
}

void main() {
  late MockPhrRepository mockPhrRepository;

  setUp(() {
    mockPhrRepository = MockPhrRepository();
    when(() => mockPhrRepository.getPatientProfile()).thenAnswer(
      (_) async => const PatientProfileModel(
        id: 'p-1',
        userId: 'u-1',
        givenName: 'Patient',
        familyName: 'Test',
        bloodType: 'O+',
      ),
    );
    when(() => mockPhrRepository.getObservations(
          category: any(named: 'category'),
          code: any(named: 'code'),
          page: any(named: 'page'),
          limit: any(named: 'limit'),
        )).thenAnswer(
      (_) async => const PhrPaginatedList(
        items: [],
        meta: PhrMeta(page: 1, limit: 20, total: 0, totalPages: 1),
      ),
    );
    when(() => mockPhrRepository.getConditions(
          clinicalStatus: any(named: 'clinicalStatus'),
          page: any(named: 'page'),
          limit: any(named: 'limit'),
        )).thenAnswer(
      (_) async => const PhrPaginatedList(
        items: [],
        meta: PhrMeta(page: 1, limit: 20, total: 0, totalPages: 1),
      ),
    );
    when(() => mockPhrRepository.getDocuments(
          page: any(named: 'page'),
          limit: any(named: 'limit'),
        )).thenAnswer(
      (_) async => const PhrPaginatedList(
        items: [],
        meta: PhrMeta(page: 1, limit: 20, total: 0, totalPages: 1),
      ),
    );
  });

  testWidgets('smoke test: app launches and displays 5 bottom navigation tabs',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authControllerProvider.overrideWith(FakeAuthController.new),
          phrRepositoryProvider.overrideWithValue(mockPhrRepository),
        ],
        child: const HealthDastaanApp(),
      ),
    );

    // Fast-forward splash screen timer
    await tester.pump(const Duration(milliseconds: 2000));
    await tester.pumpAndSettle();

    // Verify root MaterialApp rendered
    expect(find.byType(MaterialApp), findsOneWidget);

    // Verify all 5 bottom navigation tabs are visible
    expect(find.text('Home'), findsWidgets);
    expect(find.text('Book of Life'), findsOneWidget);
    expect(find.text('Mental Health'), findsOneWidget);
    expect(find.text('Doctors'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);

    // Tap on the Book of Life tab and verify navigation succeeds
    await tester.tap(find.text('Book of Life'));
    await tester.pumpAndSettle();
    expect(find.text('Patient Test'), findsOneWidget);

    // Tap on Doctors tab
    await tester.tap(find.text('Doctors'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.medical_services_outlined), findsWidgets);
  });

  testWidgets('locale switch test: switches language to Urdu and renders RTL',
      (tester) async {
    late WidgetRef capturedRef;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authControllerProvider.overrideWith(FakeAuthController.new),
          phrRepositoryProvider.overrideWithValue(mockPhrRepository),
        ],
        child: Consumer(
          builder: (context, ref, child) {
            capturedRef = ref;
            return const HealthDastaanApp();
          },
        ),
      ),
    );

    // Fast-forward splash screen timer
    await tester.pump(const Duration(milliseconds: 2000));
    await tester.pumpAndSettle();

    // Switch locale to Urdu
    capturedRef.read(localeProvider.notifier).language = AppLanguage.urdu;
    await tester.pumpAndSettle();

    // Verify Urdu text rendered for tabs
    expect(find.text('ہوم'), findsWidgets);
    expect(find.text('کتابِ زندگی'), findsOneWidget);
    expect(find.text('ذہنی صحت'), findsOneWidget);
    expect(find.text('معالجین'), findsOneWidget);
    expect(find.text('پروفائل'), findsOneWidget);

    // Verify Directionality is RTL
    final directionality = tester.widget<Directionality>(
      find.byWidgetPredicate(
        (widget) => widget is Directionality && widget.textDirection == TextDirection.rtl,
      ).first,
    );
    expect(directionality.textDirection, TextDirection.rtl);
  });
}
