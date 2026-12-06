import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:healthdastaan/app/theme/app_theme.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';
import 'package:healthdastaan/features/auth/data/auth_repository_impl.dart';
import 'package:healthdastaan/features/auth/domain/auth_repository.dart';
import 'package:healthdastaan/features/auth/presentation/register_practitioner_screen.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository mockAuthRepository;

  setUp(() {
    mockAuthRepository = MockAuthRepository();
    when(
      () => mockAuthRepository.getCurrentUser(),
    ).thenAnswer((_) async => null);
  });

  Widget buildTestWidget() {
    return ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(mockAuthRepository),
      ],
      child: MaterialApp(
        theme: AppTheme.lightTheme(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const RegisterPractitionerScreen(),
      ),
    );
  }

  testWidgets(
    'renders practitioner registration fields and specialty dropdown',
    (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('Practitioner Registration'), findsOneWidget);
      expect(find.text('Medical License & Specialty'), findsOneWidget);
      expect(find.text('Council Registration Number *'), findsOneWidget);
      expect(find.text('Next: Practitioner Profile'), findsOneWidget);
    },
  );

  testWidgets(
    'validates required fields on register submit with empty inputs',
    (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      final nextButton = find.text('Next: Practitioner Profile');
      await tester.ensureVisible(nextButton);
      await tester.tap(nextButton);
      await tester.pumpAndSettle();

      expect(
        find.text('Please enter your Medical Council Registration Number.'),
        findsOneWidget,
      );
    },
  );
}
