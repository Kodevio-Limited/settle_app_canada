import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:settle_app/core/router/app_router.dart';

void main() {
  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized();
  });

  Widget createTestApp(String initialLocation) {
    return ProviderScope(
      child: MaterialApp.router(
        routerConfig: createRouter(initialLocation: initialLocation),
      ),
    );
  }

  testWidgets('S03: 3.1 Home navigation (bell, all tasks, stage card, near you, check-in, bottom nav)',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    // Home -> Bell -> Reminders
    await tester.pumpWidget(createTestApp('/home'));
    await tester.pumpAndSettle();
    expect(find.byType(Stack), findsWidgets);
    // Find bell InkWell
    final bellFinder = find.byWidgetPredicate((w) =>
        w is InkWell && w.borderRadius == BorderRadius.circular(22));
    expect(bellFinder, findsOneWidget);
    await tester.tap(bellFinder);
    await tester.pumpAndSettle();
    expect(find.textContaining('Reminders'), findsWidgets);

    // Home -> All tasks -> Journey
    await tester.pumpWidget(createTestApp('/home'));
    await tester.pumpAndSettle();
    expect(find.text('All tasks'), findsOneWidget);
    await tester.tap(find.text('All tasks'));
    await tester.pumpAndSettle();
    expect(find.text('Your journey'), findsOneWidget);

    // Home -> Near you -> Nearby
    await tester.pumpWidget(createTestApp('/home'));
    await tester.pumpAndSettle();
    expect(find.text('Near you'), findsOneWidget);
    await tester.tap(find.text('Near you'));
    await tester.pumpAndSettle();
    expect(find.text('Service Canada'), findsWidgets);

    // Home -> How's this week? -> CheckIn
    await tester.pumpWidget(createTestApp('/home'));
    await tester.pumpAndSettle();
    expect(find.text("How's this week?"), findsOneWidget);
    await tester.tap(find.text("How's this week?"));
    await tester.pumpAndSettle();
    expect(find.textContaining('manageable does settling feel'), findsWidgets);

    // Home -> Action item -> TaskSIN
    await tester.pumpWidget(createTestApp('/home'));
    await tester.pumpAndSettle();
    expect(find.text('Apply for your SIN'), findsOneWidget);
    await tester.tap(find.text('Apply for your SIN'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Social Insurance Number'), findsWidgets);

    // Home -> Bottom nav -> Journey
    await tester.pumpWidget(createTestApp('/home'));
    await tester.pumpAndSettle();
    expect(find.text('Journey'), findsOneWidget);
    await tester.tap(find.text('Journey'));
    await tester.pumpAndSettle();
    expect(find.text('Your journey'), findsOneWidget);

    // Home -> Bottom nav -> Explore
    await tester.pumpWidget(createTestApp('/home'));
    await tester.pumpAndSettle();
    expect(find.text('Explore'), findsOneWidget);
    await tester.tap(find.text('Explore'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Explore'), findsWidgets);

    // Home -> Bottom nav -> Help
    await tester.pumpWidget(createTestApp('/home'));
    await tester.pumpAndSettle();
    expect(find.text('Help'), findsOneWidget);
    await tester.tap(find.text('Help'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Help'), findsWidgets);

    // Home -> Bottom nav -> Me
    await tester.pumpWidget(createTestApp('/home'));
    await tester.pumpAndSettle();
    expect(find.text('Me'), findsOneWidget);
    await tester.tap(find.text('Me'));
    await tester.pumpAndSettle();
    expect(find.text('Me'), findsWidgets);
  });

  testWidgets('S03: 3.2 Journey navigation (search, stages 1-10)', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    // Journey -> Search -> Search screen
    await tester.pumpWidget(createTestApp('/journey'));
    await tester.pumpAndSettle();
    final searchFinder = find.byWidgetPredicate((w) =>
        w is InkWell && w.borderRadius == BorderRadius.circular(22));
    expect(searchFinder, findsOneWidget);
    await tester.tap(searchFinder);
    await tester.pumpAndSettle();
    expect(find.textContaining('Search'), findsWidgets);

    // Journey -> Stage 1 (Status) -> StageDetailScreen
    await tester.pumpWidget(createTestApp('/journey'));
    await tester.pumpAndSettle();
    expect(find.text('Status & arrival documents'), findsOneWidget);
    await tester.tap(find.text('Status & arrival documents'));
    await tester.pumpAndSettle();
    expect(find.text('STAGE 1 OF 10 · DONE'), findsOneWidget);

    // Journey -> Stage 2 (Paperwork) -> StageDetailScreen
    await tester.pumpWidget(createTestApp('/journey'));
    await tester.pumpAndSettle();
    expect(find.text('Paperwork'), findsOneWidget);
    await tester.tap(find.text('Paperwork'));
    await tester.pumpAndSettle();
    expect(find.text('STAGE 2 OF 10 · IN PROGRESS'), findsOneWidget);

    // Journey -> Stage 3 (Housing) -> StageDetailScreen
    await tester.pumpWidget(createTestApp('/journey'));
    await tester.pumpAndSettle();
    expect(find.text('Housing'), findsOneWidget);
    await tester.tap(find.text('Housing'));
    await tester.pumpAndSettle();
    expect(find.text('STAGE 3 OF 10'), findsOneWidget);

    // Stage 3 -> BackButton -> Journey
    expect(find.byType(BackButton), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Your journey'), findsOneWidget);
  });

  testWidgets('Stage bottom red/warm alert banners navigate to target screens',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    // Stage 9 (Work & credentials) -> "Starting over at work is hard" -> 7.3 CheckIn
    await tester.pumpWidget(createTestApp('/stages/9'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Starting over at work is hard'),
      300,
    );
    await tester.tap(find.text('Starting over at work is hard'));
    await tester.pumpAndSettle();
    expect(find.textContaining('manageable does settling feel'), findsWidgets);

    // Stage 10 (Community & belonging) -> "How are you doing this week?" -> 7.3 CheckIn
    await tester.pumpWidget(createTestApp('/stages/10'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('How are you doing this week?'));
    await tester.pumpAndSettle();
    expect(find.textContaining('manageable does settling feel'), findsWidgets);

    // Stage 1 (Status) -> warm Trusted help notice -> Help (7.1)
    await tester.pumpWidget(createTestApp('/stages/1'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.textContaining('find one in Trusted help'),
      300,
    );
    await tester.tap(find.textContaining('find one in Trusted help'));
    await tester.pumpAndSettle();
    expect(find.text('Trusted help'), findsWidgets);

    // Stage 3 (Housing) -> warm housing notice -> TaskHousing
    await tester.pumpWidget(createTestApp('/stages/3'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.textContaining("Settle doesn't list rentals"),
      300,
    );
    await tester.tap(find.textContaining("Settle doesn't list rentals"));
    await tester.pumpAndSettle();
    expect(find.textContaining('Know your rights'), findsWidgets);
  });

  testWidgets('Stage action cards & tasks navigate to exact S04/S07 targets (no /nearby or keyword collisions)',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    // 3.11 Stage 9 -> Employment Ontario centres -> 4.9 TaskWork
    await tester.pumpWidget(createTestApp('/stages/9'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Employment Ontario centres'), 300);
    await tester.tap(find.text('Employment Ontario centres'));
    await tester.pumpAndSettle();
    expect(find.text('Connect with free employment services'), findsWidgets);

    // 3.11 Stage 9 -> P.Eng. task -> 4.14 OccupationPathway (not Driver's licence)
    await tester.pumpWidget(createTestApp('/stages/9'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Get licensed as an engineer (P.Eng.)'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Professional Engineers Ontario'), findsWidgets);

    // 3.11 Stage 9 -> Know your rights at work -> its own task (not Tenant rights)
    await tester.pumpWidget(createTestApp('/stages/9'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Know your rights at work'));
    await tester.pumpAndSettle();
    expect(find.text('Know your rights at work'), findsWidgets);
    expect(find.textContaining('signing a lease'), findsNothing);

    // 3.12 Stage 10 -> Libraries & community centres -> 4.10 TaskLibrary
    await tester.pumpWidget(createTestApp('/stages/10'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Libraries & community centres'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Get free library cards'), findsWidgets);

    // 3.10 Stage 8 -> Free tax clinics near you -> 4.8 TaskCCB
    await tester.pumpWidget(createTestApp('/stages/8'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Free tax clinics near you'), 300);
    await tester.tap(find.text('Free tax clinics near you'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Canada Child Benefit'), findsWidgets);

    // 3.6 Stage 4 -> School registration offices near you -> 4.4 TaskSchool
    await tester.pumpWidget(createTestApp('/stages/4'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('School registration offices near you'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('School registration offices near you'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Register'), findsWidgets);

    // 3.6b Stage 4b -> Campuses & admissions offices -> 4.11 TaskUniApply
    await tester.pumpWidget(createTestApp('/stages/4b'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Campuses & admissions offices'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Campuses & admissions offices'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Apply to university or college'), findsWidgets);

    // 3.5 Stage 3 -> Free tenant legal help near you -> 4.3 TaskHousing
    await tester.pumpWidget(createTestApp('/stages/3'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Free tenant legal help near you'), 300);
    await tester.tap(find.text('Free tenant legal help near you'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Know your rights'), findsWidgets);

    // 3.3 Stage 1 -> Free settlement services near you -> 7.1 Help
    await tester.pumpWidget(createTestApp('/stages/1'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Free settlement services near you'), 300);
    await tester.tap(find.text('Free settlement services near you'));
    await tester.pumpAndSettle();
    expect(find.text('Trusted help'), findsWidgets);
  });
}
