import 'package:flutter_test/flutter_test.dart';
import 'package:fitness_tracker_app/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp(uid: 'test-user-id'));

    // Verify the title "Fitness Tracker" is present
    expect(find.text('Fitness Tracker'), findsOneWidget);
  });
}
