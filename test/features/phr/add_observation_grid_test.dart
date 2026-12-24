import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:healthdastaan/app/theme/app_theme.dart';
import 'package:healthdastaan/core/l10n/generated/app_localizations.dart';
import 'package:healthdastaan/features/phr/application/observations_controller.dart';
import 'package:healthdastaan/features/phr/data/models/observation_model.dart';
import 'package:healthdastaan/features/phr/data/models/phr_meta_model.dart';
import 'package:healthdastaan/features/phr/presentation/observations/add_observation_screen.dart';

class _FakeObservationsController extends ObservationsController {
  _FakeObservationsController(this._items);

  final List<ObservationModel> _items;

  @override
  Future<PhrPaginatedList<ObservationModel>> build() async {
    return PhrPaginatedList<ObservationModel>(
      items: List<ObservationModel>.from(_items),
      meta: const PhrMeta(page: 1, limit: 20, total: 0, totalPages: 1),
    );
  }

  @override
  Future<void> createObservation({
    required String category,
    required String code,
    required String codeDisplay,
    double? valueNumeric,
    String? valueString,
    String? unit,
    String? unitCode,
    String? codeSystem,
    String? effectiveTime,
    List<Map<String, dynamic>>? components,
  }) async {
    final created = ObservationModel(
      id: 'obs-new',
      category: category,
      code: code,
      codeDisplay: codeDisplay,
      valueNumeric: valueNumeric,
      valueString: valueString,
      unit: unit,
      unitCode: unitCode,
      effectiveTime: '2026-12-23T08:00:00.000Z',
    );
    _items.insert(0, created);
    state = AsyncData(
      PhrPaginatedList<ObservationModel>(
        items: List<ObservationModel>.from(_items),
        meta: PhrMeta(
          page: 1,
          limit: 20,
          total: _items.length,
          totalPages: 1,
        ),
      ),
    );
  }
}

Widget _buildTestApp({
  required List<ObservationModel> items,
  Locale locale = const Locale('en'),
}) {
  return ProviderScope(
    overrides: [
      observationsControllerProvider.overrideWith(
        () => _FakeObservationsController(items),
      ),
      latestVitalsProvider.overrideWith((ref) async {
        final map = <String, ObservationModel>{};
        for (final item in items) {
          map.putIfAbsent(item.code, () => item);
        }
        return map;
      }),
    ],
    child: MaterialApp(
      locale: locale,
      theme: AppTheme.lightTheme(locale: locale),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('en'), Locale('ur')],
      home: const AddObservationScreen(),
    ),
  );
}

void main() {
  testWidgets(
    'displays 7 vital tiles with empty state, opens form on tap, and updates tile on save',
    (
      tester,
    ) async {
      final items = <ObservationModel>[];
      await tester.pumpWidget(_buildTestApp(items: items));
      await tester.pumpAndSettle();

      for (final key in [
        'blood_pressure',
        'heart_rate',
        'blood_glucose',
        'body_temp',
        'spo2',
        'weight',
        'height',
      ]) {
        expect(find.byKey(ValueKey('vital-tile-$key')), findsOneWidget);
      }
      expect(find.text('No reading yet'), findsNWidgets(7));
      expect(find.text('View trend'), findsNWidgets(7));
      final trend = find.widgetWithText(TextButton, 'View trend').first;
      expect(tester.getSize(trend).height, greaterThanOrEqualTo(48));

      await tester.tap(find.byKey(const ValueKey('vital-tile-heart_rate')));
      await tester.pumpAndSettle();

      expect(find.text('Change vital'), findsOneWidget);
      await tester.enterText(find.byType(TextFormField).first, '76');
      await tester.tap(find.byType(ElevatedButton));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('vital-tile-heart_rate')),
        findsOneWidget,
      );
      expect(find.textContaining('76 bpm'), findsOneWidget);
    },
  );

  testWidgets('renders vitals grid cleanly in Urdu RTL', (tester) async {
    await tester.pumpWidget(
      _buildTestApp(items: <ObservationModel>[], locale: const Locale('ur')),
    );
    await tester.pumpAndSettle();

    expect(find.text('ابھی کوئی ریڈنگ نہیں'), findsNWidgets(7));
    expect(find.text('رجحان دیکھیں'), findsNWidgets(7));
    final trend = find.widgetWithText(TextButton, 'رجحان دیکھیں').first;
    expect(tester.getSize(trend).height, greaterThanOrEqualTo(48));
    final directionality = tester.widget<Directionality>(
      find.byType(Directionality).first,
    );
    expect(directionality.textDirection, TextDirection.rtl);
  });
}
