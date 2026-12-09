// This is a basic Flutter widget test for Phum Kasikor app.
//
import 'package:flutter_test/flutter_test.dart';
import 'package:phum_kasikors/main.dart';

void main() {
  testWidgets('App loads splash screen', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());

    // Verify that splash screen loads with app title
    expect(find.text('PHUM KASIKOR'), findsAtLeastNWidgets(1));
  });
}
