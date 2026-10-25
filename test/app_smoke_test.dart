import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:healthdastaan/app/app.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';

void main() {
  testWidgets('smoke test: app launches and displays 5 bottom navigation tabs',
      (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: HealthDastaanApp(),
      ),
    );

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
    expect(find.byIcon(Icons.auto_stories_outlined), findsWidgets);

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
        child: Consumer(
          builder: (context, ref, child) {
            capturedRef = ref;
            return const HealthDastaanApp();
          },
        ),
      ),
    );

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
