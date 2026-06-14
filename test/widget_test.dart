import 'package:abo_elmowalida/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// IMPORTANT: Change 'abo_el_mowalida_tycoon' to your actual Flutter project name
// which you can find at the top of your pubspec.yaml file.
import 'package:abo_elmowalida/main.dart';

void main() {
  testWidgets('GameScreen loads successfully', (WidgetTester tester) async {
    // 1. Pump the exact same widget tree we use in main.dart
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          home: GameScreen(),
        ),
      ),
    );

    // 2. Allow the Flame engine and Riverpod to initialize
    await tester.pumpAndSettle();

    // 3. Verify that our GameScreen was successfully added to the tree
    expect(find.byType(GameScreen), findsOneWidget);
  });
}