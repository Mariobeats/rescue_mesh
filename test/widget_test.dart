import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rescue_mesh/screens/home_screen.dart';

void main() {
  testWidgets('Home screen shows SOS controls', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: HomeScreen()));
    await tester.pump();

    expect(find.text('RescueMesh'), findsOneWidget);
    expect(find.text('Swipe SOS Emergency'), findsOneWidget);
    expect(find.text('No active emergency'), findsOneWidget);
  });
}
