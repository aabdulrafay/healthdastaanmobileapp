import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:healthdastaan/app/theme/app_theme.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';
import 'package:healthdastaan/features/auth/data/auth_repository.dart';
import 'package:healthdastaan/features/auth/presentation/register_practitioner_screen.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository mockAuthRepository;

  setUp(() {
    mockAuthRepository = MockAuthRepository();
    when(() => mockAuthRepository.getCurrentUser()).thenAnswer((_) async => null);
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

  testWidgets('renders practitioner registration fields and specialty dropdown',
      (tester) async {
    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();

    expect(find.text('Practitioner Registration'), findsOneWidget);
    expect(find.text('Practitioner Credentialing'), findsOneWidget);
    expect(find.text('1. Medical Credentials & Licensing'), findsOneWidget);
    expect(find.text('Registration / License Number *'), findsOneWidget);
    expect(find.text('First Name *'), findsOneWidget);
    expect(find.text('Password *'), findsOneWidget);
    expect(find.text('Confirm Password *'), findsOneWidget);
    expect(find.text('Register Practitioner Credentials'), findsOneWidget);
  });

  testWidgets('validates required fields on register submit with empty inputs',
      (tester) async {
    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();

    // Scroll to submit button and tap
    await tester.ensureVisible(find.text('Register Practitioner Credentials'));
    await tester.tap(find.text('Register Practitioner Credentials'));
    await tester.pumpAndSettle();

    expect(find.text('Registration number is required'), findsOneWidget);
    expect(find.text('First Name is required'), findsOneWidget);
    expect(find.text('Password is required'), findsOneWidget);
  });
}
