import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos_frontend/main.dart';

void main() {
  testWidgets('POS App smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const POSApp());

    // Verify that the dashboard loads
    expect(find.text('Your Products'), findsOneWidget);
    expect(find.text('Manage your inventory.'), findsOneWidget);
  });
}
