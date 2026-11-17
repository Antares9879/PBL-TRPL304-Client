import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hello_flutter_4342511002/screens/splash_screen.dart';

void main() {
  testWidgets('SplashScreen animates and completes within 2.5 - 3 seconds', (
    WidgetTester tester,
  ) async {
    var completed = false;

    await tester.pumpWidget(
      MaterialApp(
        home: SplashScreen(
          onCompleted: () => completed = true,
        ),
      ),
    );

    expect(find.text('RAHAYU AGRO FARM'), findsOneWidget);
    expect(find.text('Smart Breeding\nDomba'), findsOneWidget);
    expect(find.byType(CustomPaint), findsWidgets);

    // Belum selesai pada 2.0 detik
    await tester.pump(const Duration(milliseconds: 2000));
    expect(completed, isFalse);

    // Selesai pada 2.75 detik (rentang 2.5 - 3 detik)
    await tester.pump(const Duration(milliseconds: 800));
    expect(completed, isTrue);
  });
}
