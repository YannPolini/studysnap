import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import '../test_services.dart';
import 'package:starter_flutter/services/ai_service.dart';
import 'package:starter_flutter/models/card_deck.dart';
import 'package:starter_flutter/screens/study_screen.dart';
import 'package:starter_flutter/theme/app_theme.dart';
import 'package:starter_flutter/widgets/study_summary.dart';

void main() {
  testWidgets('A full study round reveals cards and updates the deck score',
      (tester) async {
    tester.view.physicalSize = const Size(450, 1100);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(testApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Flutter fundamentals'));
    await tester.pumpAndSettle();
    for (var index = 0; index < 5; index++) {
      expect(find.text('Card ${index + 1} of 5'), findsOneWidget);
      expect(
          tester
              .widget<FilledButton>(find.widgetWithText(FilledButton, 'Known'))
              .onPressed,
          isNull);
      await tester.tap(find.text('Reveal answer'));
      await tester.pumpAndSettle();
      if (index == 0) {
        expect(find.text('A description of part of the user interface.'),
            findsOneWidget);
      }
      await tester.tap(find.text(index < 2 ? 'Known' : 'Repeat'));
      await tester.pumpAndSettle();
    }
    expect(find.text('2 known'), findsOneWidget);
    expect(find.text('3 to repeat'), findsOneWidget);
    expect(find.text('40%'), findsOneWidget);
    await tester.tap(find.text('Back to decks'));
    await tester.pumpAndSettle();
    expect(find.text('Last round: 40% known'), findsOneWidget);
  });

  testWidgets(
      'A blank title keeps the draft and a corrected title creates a deck',
      (tester) async {
    tester.view.physicalSize = const Size(450, 1100);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(testApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('New deck'));
    await tester.pumpAndSettle();
    final title = find.byKey(const ValueKey('deck-title'));
    final source = find.byKey(const ValueKey('source-text'));
    await tester.enterText(title, '   ');
    await tester.enterText(source, 'Flutter widgets');
    await tester.tap(find.text('Generate cards'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a deck title.'), findsOneWidget);
    expect(
        tester.widget<TextField>(source).controller!.text, 'Flutter widgets');
    await tester.enterText(title, '  My notes  ');
    await tester.tap(find.text('Generate cards'));
    await tester.pumpAndSettle();
    expect(find.text('My notes'), findsOneWidget);
    expect(find.text('4 decks · 20 cards to explore'), findsOneWidget);
  });

  testWidgets('Generation failure keeps the draft open and allows a retry',
      (tester) async {
    await tester.pumpWidget(testApp(decks: [], ai: AiService(apiKey: '')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('New deck'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('deck-title')), 'Cells');
    await tester.enterText(
        find.byKey(const ValueKey('source-text')), 'Mitosis');
    await tester.ensureVisible(find.text('Generate cards'));
    await tester.tap(find.text('Generate cards'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Set OPENAI_API_KEY'), findsOneWidget);
    expect(find.text('Mitosis'), findsOneWidget);
    expect(find.text('Generate cards'), findsOneWidget);
  });

  testWidgets('A selected photo can be previewed and removed', (tester) async {
    await tester.pumpWidget(testApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('New deck'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Image'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Camera'));
    await tester.tap(find.text('Camera'));
    await tester.pumpAndSettle();

    expect(find.bySemanticsLabel('Selected study photo'), findsOneWidget);
    await tester.ensureVisible(find.text('Remove photo'));
    await tester.tap(find.text('Remove photo'));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Selected study photo'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'Cancellation preserves a deck and confirmation removes only that deck',
      (tester) async {
    await tester.pumpWidget(testApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Options for Flutter fundamentals'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete deck'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Flutter fundamentals'), findsOneWidget);

    await tester.tap(find.byTooltip('Options for Flutter fundamentals'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete deck'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete deck'));
    await tester.pumpAndSettle();
    expect(find.text('Deck deleted'), findsOneWidget);
    expect(find.text('Flutter fundamentals'), findsNothing);
    expect(find.text('Getting to know Dart'), findsOneWidget);
    expect(find.text('2 decks · 10 cards to explore'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('An empty overview still offers a clear create action',
      (tester) async {
    await tester.pumpWidget(testApp(decks: []));
    await tester.pumpAndSettle();
    expect(find.text('Your first deck starts here'), findsOneWidget);
    await tester.tap(find.text('Create a deck'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('deck-title')), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Your first deck starts here'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('An empty deck cannot crash study progress calculations',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
        theme: AppTheme.light,
        home: StudyScreen(
            deck: CardDeck(
                id: 'empty',
                title: 'Empty',
                createdAt: DateTime(2026),
                cards: []))));
    expect(find.text('No cards in this deck'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Home and generator fit a small screen with large text',
      (tester) async {
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(testApp());
    await tester.pumpAndSettle();
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('New deck'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Generate cards'), 200,
        scrollable: find.byType(Scrollable).first);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'Summary displays zero percent for a round with all cards marked repeat',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
            body: SingleChildScrollView(
                child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: StudySummary(
                        knownCount: 0,
                        totalCount: 5,
                        score: 0,
                        onStudyAgain: () {},
                        onBackToDecks: () {}))))));
    expect(find.text('0 known'), findsOneWidget);
    expect(find.text('5 to repeat'), findsOneWidget);
    expect(find.text('0%'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
