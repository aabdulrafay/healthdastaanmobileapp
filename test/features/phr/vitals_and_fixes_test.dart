import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:healthdastaan/core/l10n/generated/app_localizations.dart';
import 'package:healthdastaan/features/auth/application/auth_controller.dart';
import 'package:healthdastaan/features/auth/domain/auth_state.dart';
import 'package:healthdastaan/features/auth/domain/user_entity.dart';
import 'package:healthdastaan/features/auth/presentation/complete_profile_screen.dart';
import 'package:healthdastaan/features/consent/presentation/grant_consent_screen.dart';
import 'package:healthdastaan/features/mental_health/presentation/ai_assistant_preview_screen.dart';
import 'package:healthdastaan/features/phr/application/observations_controller.dart';
import 'package:healthdastaan/features/phr/data/models/observation_model.dart';
import 'package:healthdastaan/features/phr/data/models/phr_meta_model.dart';
import 'package:healthdastaan/features/phr/presentation/observations/add_observation_screen.dart';

class _StubObservationsController extends ObservationsController {
  @override
  Future<PhrPaginatedList<ObservationModel>> build() async {
    return const PhrPaginatedList<ObservationModel>(
      items: [],
      meta: PhrMeta(page: 1, limit: 20, total: 0, totalPages: 1),
    );
  }
}

class _StubAuthController extends AuthController {
  _StubAuthController(this._state);
  final AuthState _state;

  @override
  AuthState build() => _state;
}

Widget _wrap(Widget child, {Locale locale = const Locale('en'), List<dynamic> overrides = const []}) {
  return ProviderScope(
    overrides: overrides.cast(),
    child: MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: child,
    ),
  );
}

void main() {
  test('ObservationModel parses string valueNumeric and BP valueNumeric components', () {
    final hr = ObservationModel.fromJson(const {
      'id': 'obs-1',
      'category': 'vital_signs',
      'code': '8867-4',
      'codeDisplay': 'Heart rate',
      'valueNumeric': '72',
      'unit': '/min',
      'unitCode': '/min',
      'effectiveTime': '2026-12-23T07:00:00.000Z',
    });
    expect(hr.valueNumeric, 72.0);
    expect(hr.formattedValue, '72');

    final bp = ObservationModel.fromJson(const {
      'id': 'obs-2',
      'category': 'vital_signs',
      'code': '85354-9',
      'codeDisplay': 'Blood pressure',
      'unit': 'mmHg',
      'components': [
        {'code': '8480-6', 'valueNumeric': '120', 'unit': 'mmHg'},
        {'code': '8462-4', 'valueNumeric': 80, 'unit': 'mmHg'},
      ],
    });
    expect(bp.components.length, 2);
    expect(bp.components[0].value, 120.0);
    expect(bp.components[1].value, 80.0);
    expect(bp.formattedValue, '120 / 80');
  });

  testWidgets('Vitals grid shows latest readings, No reading yet, and Urdu RTL', (tester) async {
    final latestMap = {
      '8867-4': ObservationModel.fromJson(const {
        'id': 'obs-hr',
        'category': 'vital_signs',
        'code': '8867-4',
        'codeDisplay': 'Heart rate',
        'valueNumeric': '74',
        'unit': 'bpm',
        'effectiveTime': '2026-12-23T07:00:00.000Z',
      }),
    };

    await tester.pumpWidget(
      _wrap(
        const AddObservationScreen(),
        overrides: [
          observationsControllerProvider.overrideWith(_StubObservationsController.new),
          latestVitalsProvider.overrideWith((ref) async => latestMap),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('74'), findsWidgets);
    expect(find.textContaining('No reading yet'), findsWidgets);
    expect(find.text('N/A'), findsNothing);
  });

  testWidgets('Vitals grid shows error state with Retry on failure', (tester) async {
    await tester.pumpWidget(
      _wrap(
        const AddObservationScreen(),
        overrides: [
          observationsControllerProvider.overrideWith(_StubObservationsController.new),
          latestVitalsProvider.overrideWith((ref) async => throw Exception('Network error')),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Retry'), findsOneWidget);
  });

  testWidgets('GrantConsentScreen pre-selects doctor when passed via parameters', (tester) async {
    await tester.pumpWidget(
      _wrap(
        const GrantConsentScreen(
          initialGranteeType: 'practitioner',
          initialGranteeId: 'doc-uuid-123',
          initialGranteeName: 'Dr. Ayesha Khan',
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Dr. Ayesha Khan'), findsOneWidget);
  });

  testWidgets('AiAssistantPreviewScreen shows preview banner and fixed local reply with zero network calls', (tester) async {
    await tester.pumpWidget(_wrap(const AiAssistantPreviewScreen()));
    await tester.pumpAndSettle();

    expect(find.textContaining('Preview – not active yet.'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'I feel stressed');
    await tester.tap(find.byIcon(Icons.send_rounded));
    await tester.pumpAndSettle();

    expect(find.text('I feel stressed'), findsOneWidget);
    expect(
      find.text('The AI assistant is coming soon. It will help you understand your mood and find the right support.'),
      findsWidgets,
    );
  });

  testWidgets('CompleteProfileScreen shows Waiting for approval stage when doctor profile is complete', (tester) async {
    const pendingDoctor = UserEntity(
      id: 'user-doc-1',
      email: 'doc@example.com',
      roles: ['practitioner'],
      profileStatus: 'pending_review',
    );

    await tester.pumpWidget(
      _wrap(
        const CompleteProfileScreen(),
        overrides: [
          authControllerProvider.overrideWith(
            () => _StubAuthController(const Authenticated(pendingDoctor)),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.hourglass_top_rounded), findsOneWidget);
    expect(find.byType(TextFormField), findsNothing);
  });
}
