import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resto_reservation/main.dart';

void main() {
  testWidgets('App starts correctly', (WidgetTester tester) async {
    await tester.pumpWidget(const RestoReserveApp());
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
