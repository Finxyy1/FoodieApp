// Basic smoke test for FoodieApp

import 'package:flutter_test/flutter_test.dart';
import 'package:uas_keplkelompok10/main.dart';

void main() {
  testWidgets('FoodieApp smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const FoodieApp(isLoggedIn: false));
    await tester.pumpAndSettle();

    // Verify that the login page is shown with FoodieApp title.
    expect(find.text('FoodieApp'), findsOneWidget);
  });
}
