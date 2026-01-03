import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:occazcar_mobile/main.dart';

void main() {
  testWidgets('App should start with SplashScreen', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const OccazCarApp());

    // Verify that SplashScreen is displayed with OccazCar text
    expect(find.text('OccazCar'), findsOneWidget);

    // Verify that the car icon is displayed
    expect(find.byIcon(Icons.directions_car), findsOneWidget);

    // Verify loading indicator is present
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });
}