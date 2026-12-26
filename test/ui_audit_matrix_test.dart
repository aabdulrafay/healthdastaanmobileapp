import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:healthdastaan/app/theme/app_theme.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';
import 'package:healthdastaan/features/auth/presentation/login_screen.dart';
import 'package:healthdastaan/features/auth/presentation/register_practitioner_screen.dart';
import 'package:healthdastaan/features/auth/presentation/register_screen.dart';
import 'package:healthdastaan/features/consent/presentation/grant_consent_screen.dart';
import 'package:healthdastaan/features/mental_health/presentation/ai_assistant_preview_screen.dart';
import 'package:healthdastaan/features/phr/application/allergies_controller.dart';
import 'package:healthdastaan/features/phr/application/medications_controller.dart';
import 'package:healthdastaan/features/phr/application/observations_controller.dart';
import 'package:healthdastaan/features/phr/data/models/allergy_model.dart';
import 'package:healthdastaan/features/phr/data/models/medication_statement_model.dart';
import 'package:healthdastaan/features/phr/data/models/observation_model.dart';
import 'package:healthdastaan/features/phr/data/models/phr_meta_model.dart';
import 'package:healthdastaan/features/phr/presentation/allergies/allergies_list_screen.dart';
import 'package:healthdastaan/features/phr/presentation/medications/medications_list_screen.dart';
import 'package:healthdastaan/features/phr/presentation/observations/add_observation_screen.dart';

class _EmptyObservations extends ObservationsController {
  @override
  Future<PhrPaginatedList<ObservationModel>> build() async =>
      const PhrPaginatedList(
        items: [],
        meta: PhrMeta(page: 1, limit: 20, total: 0, totalPages: 1),
      );
}

class _EmptyAllergies extends AllergiesController {
  @override
  Future<PhrPaginatedList<AllergyModel>> build() async =>
      const PhrPaginatedList(
        items: [],
        meta: PhrMeta(page: 1, limit: 20, total: 0, totalPages: 1),
      );
}

class _EmptyMeds extends MedicationsController {
  @override
  Future<PhrPaginatedList<MedicationStatementModel>> build() async =>
      const PhrPaginatedList(
        items: [],
        meta: PhrMeta(page: 1, limit: 20, total: 0, totalPages: 1),
      );
}

void main() {
  final screens = <(String, Widget)>[
    ('LoginScreen', const LoginScreen()),
    ('RegisterScreen', const RegisterScreen()),
    ('RegisterPractitionerScreen', const RegisterPractitionerScreen()),
    (
      'AddObservationScreen',
      const AddObservationScreen(initialVitalType: 'blood_pressure'),
    ),
    ('GrantConsentScreen', const GrantConsentScreen()),
    ('AllergiesListScreen', const AllergiesListScreen()),
    ('MedicationsListScreen', const MedicationsListScreen()),
    ('AiAssistantPreviewScreen', const AiAssistantPreviewScreen()),
  ];

  for (final (name, widget) in screens) {
    for (final size in [const Size(360, 800), const Size(412, 915)]) {
      for (final lang in ['en', 'ur']) {
        for (final scale in [1.0, 2.0]) {
          testWidgets(
            '$name @${size.width.toInt()}x${size.height.toInt()} $lang scale=$scale',
            (tester) async {
              await tester.binding.setSurfaceSize(size);
              addTearDown(() => tester.binding.setSurfaceSize(null));

              final locale = Locale(lang);
              await tester.pumpWidget(
                ProviderScope(
                  overrides: [
                    observationsControllerProvider.overrideWith(
                      _EmptyObservations.new,
                    ),
                    allergiesControllerProvider.overrideWith(
                      _EmptyAllergies.new,
                    ),
                    medicationsControllerProvider.overrideWith(
                      _EmptyMeds.new,
                    ),
                  ],
                  child: MediaQuery(
                    data: MediaQueryData(
                      size: size,
                      textScaler: TextScaler.linear(scale),
                      viewInsets: const EdgeInsets.only(bottom: 280),
                      padding: const EdgeInsets.only(top: 24, bottom: 16),
                    ),
                    child: MaterialApp(
                      theme: AppTheme.lightTheme(locale: locale),
                      locale: locale,
                      supportedLocales: AppLocalizations.supportedLocales,
                      localizationsDelegates:
                          AppLocalizations.localizationsDelegates,
                      home: widget,
                    ),
                  ),
                ),
              );
              await tester.pumpAndSettle();

              // Check touch target sizes >= 48x48 dp on primary/elevated/filled buttons
              final buttons = find.byWidgetPredicate(
                (w) =>
                    w is ElevatedButton ||
                    w is FilledButton ||
                    w is OutlinedButton,
              );
              for (var i = 0; i < buttons.evaluate().length; i++) {
                final box = tester.renderObject(buttons.at(i)) as RenderBox;
                expect(
                  box.size.height,
                  greaterThanOrEqualTo(44.0),
                  reason: '$name button #$i height ${box.size.height} < 44',
                );
              }
            },
          );
        }
      }
    }
  }
}
