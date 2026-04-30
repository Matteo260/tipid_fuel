import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// ✅ Siguraduhin na tama ang package name
import 'package:tipid_fuel/main.dart';

void main() {
  testWidgets('TipidFuel app loads successfully', (WidgetTester tester) async {
    // ✅ UPDATE: FuelTrackApp ang class name mo, at kailangan ng isLoggedIn na bool
    await tester.pumpWidget(const FuelTrackApp(isLoggedIn: false));

    // Basic check: Sinisiguro nitong nag-load ang MaterialApp
    expect(find.byType(MaterialApp), findsOneWidget);
    
    // Check if branding exists (Optional check para sa title)
    // expect(find.text('TipidFuel'), findsOneWidget);
  });
}