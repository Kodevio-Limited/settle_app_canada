import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:settle_app/core/data/explore_figma_data.dart';
import 'package:settle_app/core/router/app_router.dart';
import 'package:settle_app/features/explore/providers/explore_providers.dart';
import 'package:settle_app/features/explore/screens/explore_detail_templates.dart';
import 'package:settle_app/features/explore/screens/explore_list_screens.dart';

Widget _wrap(Widget child) => ProviderScope(child: MaterialApp(home: child));

void main() {
  testWidgets('ExploreDetailTemplateScreen renders 2x2 grid, Good to know, and Save', (tester) async {
    await tester.pumpWidget(
      _wrap(ExploreDetailTemplateScreen(data: kExploreDetailPages['fun-skate']!)),
    );
    expect(find.text('Fun skate at Celebration Square'), findsOneWidget);
    expect(find.text('Good to know'), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(find.text('Add to calendar'), findsOneWidget);
    expect(find.text('Save'), findsOneWidget);
    await tester.tap(find.text('Save'));
    await tester.pump();
    expect(find.text('Saved'), findsOneWidget);
  });

  testWidgets('ExploreListTemplateScreen renders 20.6 This weekend groups', (tester) async {
    await tester.pumpWidget(
      _wrap(ExploreListTemplateScreen(page: kExploreListPages['events']!)),
    );
    expect(find.text('This weekend'), findsNWidgets(2));
    expect(find.text('Fun skate at Celebration Square'), findsOneWidget);
    expect(find.text('Newcomer welcome coffee'), findsOneWidget);
  });

  testWidgets('ExploreSavedScreen (20.9) displays 3 places + 1 offer and filters', (tester) async {
    await tester.pumpWidget(_wrap(const ExploreSavedScreen()));
    expect(find.byIcon(Icons.bookmark_border_rounded), findsNothing);
    expect(find.text('Mississauga Celebration Square'), findsOneWidget);
    expect(find.text('[Offer] on winter coats and boots'), findsOneWidget);
    await tester.tap(find.text('Offers'));
    await tester.pump();
    expect(find.text('[Offer] on winter coats and boots'), findsOneWidget);
    expect(find.text('Mississauga Celebration Square'), findsNothing);
  });

  testWidgets('ExploreOfferDetail (20.8) renders promo code and actions', (tester) async {
    await tester.pumpWidget(
      _wrap(ExploreDetailTemplateScreen(data: kExploreDetailPages['partner-winter-coats']!)),
    );
    expect(find.text('SETTLE20'), findsOneWidget);
    expect(find.text('Copy code'), findsOneWidget);

    await tester.tap(find.text('Copy code'));
    await tester.pump();
    expect(find.text('Copied'), findsOneWidget);
    expect(find.text('Copied SETTLE20'), findsOneWidget);
  });

  testWidgets('ExploreCityScreen updates exploreCityProvider', (tester) async {
    final container = ProviderContainer();
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: ExploreCityScreen()),
      ),
    );
    await tester.tap(find.text('Toronto, ON'));
    await tester.pump();
    expect(container.read(exploreCityProvider), 'Toronto');
  });

  testWidgets('Explore filter chips open 20.10 ExploreFiltersScreen and filter results', (tester) async {
    await tester.binding.setSurfaceSize(const Size(600, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final router = createRouter(initialLocation: '/explore');
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();

    // Tapping 'Offers' opens 20.10 Filters sheet with Offers pre-selected
    await tester.tap(find.text('Offers'));
    await tester.pumpAndSettle();

    expect(find.byType(ExploreFiltersScreen), findsOneWidget);
    expect(find.text('Filters'), findsOneWidget);
    expect(find.text('Hide sponsored offers'), findsOneWidget);
    expect(find.textContaining('results'), findsOneWidget);

    // Confirming 'Show N results' returns to Explore filtered to offers
    await tester.tap(find.textContaining('results'));
    await tester.pumpAndSettle();
    expect(find.text('[Partner store] · winter coats'), findsOneWidget);
    expect(find.text('Fun skate at Celebration Square'), findsNothing);

    // Tapping 'Free' -> 20.10 -> Reset restores all Explore sections
    await tester.tap(find.text('Free'));
    await tester.pumpAndSettle();
    expect(find.byType(ExploreFiltersScreen), findsOneWidget);

    await tester.tap(find.text('Reset'));
    await tester.pumpAndSettle();
    expect(find.text('Fun skate at Celebration Square'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('[Partner store] · winter coats'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('[Partner store] · winter coats'), findsOneWidget);
  });
}
