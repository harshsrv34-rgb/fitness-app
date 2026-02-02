import 'package:flutter_test/flutter_test.dart';
import 'package:universal_health/main.dart';

void main() {
  testWidgets('App shows splash screen initially', (WidgetTester tester) async {
    await tester.pumpWidget(const UniversalHealthApp());

    // Verify splash screen is shown
    expect(find.text('UNIVERSAL'), findsOneWidget);
    expect(find.text('HEALTH'), findsOneWidget);
  });
}
