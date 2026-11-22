import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hello_flutter_4342511002/screens/splash_screen.dart';

void main() {
  testWidgets('App logo assets are bundled and render without error', (tester) async {
    final fullLogo = await rootBundle.load('assets/images/app_logo.png');
    final markLogo = await rootBundle.load('assets/images/app_logo_mark.png');

    expect(fullLogo.lengthInBytes, greaterThan(0));
    expect(markLogo.lengthInBytes, greaterThan(0));

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              Image.asset('assets/images/app_logo.png', width: 64, height: 64),
              Image.asset('assets/images/app_logo_mark.png', width: 32, height: 32),
            ],
          ),
        ),
      ),
    );

    expect(find.byType(Image), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });

  testWidgets('SplashScreen uses sheep logo image instead of leaf icon', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: SplashScreen(onCompleted: () {}),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.byIcon(Icons.eco_outlined), findsNothing);
    expect(find.byType(Image), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 2800));
  });
}
