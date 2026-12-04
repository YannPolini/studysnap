import 'package:flutter_test/flutter_test.dart';
import 'test_services.dart';

void main() {
  testWidgets('StudySnap opens its saved deck overview', (tester) async {
    await tester.pumpWidget(testApp());

    await tester.pumpAndSettle();
    expect(find.text('StudySnap'), findsOneWidget);
    expect(find.text('My decks'), findsOneWidget);
    expect(find.text('Flutter fundamentals'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
