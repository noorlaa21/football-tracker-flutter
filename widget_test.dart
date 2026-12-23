import 'package:flutter_test/flutter_test.dart';
import 'package:football_tracker/main.dart';

void main() {
  testWidgets('App starts without crashing', (WidgetTester tester) async {
    await tester.pumpWidget(const FootballTrackerApp());
    expect(find.text('Favorites'), findsOneWidget);
  });
}