import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:healthdastaan/app/theme/app_theme.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';
import 'package:healthdastaan/features/consent/presentation/grant_consent_screen.dart';
import 'package:healthdastaan/features/phr/application/allergies_controller.dart';
import 'package:healthdastaan/features/phr/data/models/allergy_model.dart';
import 'package:healthdastaan/features/phr/data/models/phr_meta_model.dart';
import 'package:healthdastaan/features/phr/presentation/allergies/allergies_list_screen.dart';

class _EmptyAllergies extends AllergiesController {
  @override
  Future<PhrPaginatedList<AllergyModel>> build() async =>
      const PhrPaginatedList(
        items: [],
        meta: PhrMeta(page: 1, limit: 20, total: 0, totalPages: 1),
      );
}

void main() {
  for (final language in ['en', 'ur']) {
    for (final width in [360.0, 390.0]) {
      testWidgets('consent and allergy steps at $width in $language', (
        tester,
      ) async {
        await tester.binding.setSurfaceSize(Size(width, 800));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        final locale = Locale(language);
        final copy = await AppLocalizations.delegate.load(locale);
        Future<void> show(Widget screen) async {
          await tester.pumpWidget(
            ProviderScope(
              overrides: [
                allergiesControllerProvider.overrideWith(_EmptyAllergies.new),
              ],
              child: MaterialApp(
                theme: AppTheme.lightTheme(locale: locale),
                locale: locale,
                supportedLocales: AppLocalizations.supportedLocales,
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                home: screen,
              ),
            ),
          );
          await tester.pumpAndSettle();
        }

        Future<void> tap(String label) async {
          final target = find.text(label).last;
          await tester.ensureVisible(target);
          await tester.pumpAndSettle();
          await tester.tap(target);
          await tester.pumpAndSettle();
        }

        await show(const GrantConsentScreen());
        await tap(copy.uxNext);
        expect(find.text(copy.invalidGrantee), findsOneWidget);
        await show(
          const GrantConsentScreen(
            key: ValueKey('preselected'),
            initialGranteeId: 'doctor',
            initialGranteeName: 'Dr Test',
          ),
        );
        expect(find.text('Dr Test'), findsOneWidget);
        await tap(copy.uxNext);
        expect(find.text(copy.uxStep(2, 3)), findsOneWidget);
        await tap(copy.mobileAllClinicalRecords);
        await tap(copy.uxVitals);
        await tap(copy.uxNext);
        expect(find.text(copy.mobileAuthorizeGrantConsent), findsOneWidget);
        await tap(copy.mobileBack);
        expect(find.text(copy.uxVitals), findsOneWidget);
        await tap(copy.mobileBack);
        expect(find.text('Dr Test'), findsOneWidget);
        await show(const AllergiesListScreen());
        await tap(copy.mobileAddAllergy);
        await tap(copy.uxNext);
        expect(find.text(copy.uxRequired), findsOneWidget);
        await tester.enterText(
          find.byType(EditableText).first,
          'Test substance',
        );
        await tap(copy.uxNext);
        expect(find.text(copy.uxStep(2, 2)), findsOneWidget);
        await tester.enterText(find.byType(EditableText).first, '');
        await tap(copy.mobileSave);
        expect(find.text(copy.uxRequired), findsOneWidget);
        await tap(copy.mobileBack);
        expect(find.text('Test substance'), findsOneWidget);
      });
    }
  }
}
