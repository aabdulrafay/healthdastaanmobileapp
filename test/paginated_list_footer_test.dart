import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:healthdastaan/core/widgets/paginated_list_footer.dart';

void main() {
  testWidgets('PaginatedListFooter shows Load more, spinner, and End of list', (
    tester,
  ) async {
    var tapped = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PaginatedListFooter(
            hasMore: true,
            isLoadingMore: false,
            itemCount: 20,
            onLoadMore: () => tapped = true,
          ),
        ),
      ),
    );

    expect(find.text('Load more'), findsOneWidget);
    await tester.tap(find.text('Load more'));
    expect(tapped, isTrue);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PaginatedListFooter(
            hasMore: true,
            isLoadingMore: true,
            itemCount: 20,
            onLoadMore: () {},
          ),
        ),
      ),
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PaginatedListFooter(
            hasMore: false,
            isLoadingMore: false,
            itemCount: 20,
            onLoadMore: () {},
          ),
        ),
      ),
    );
    expect(find.text('End of list'), findsOneWidget);
  });
}
