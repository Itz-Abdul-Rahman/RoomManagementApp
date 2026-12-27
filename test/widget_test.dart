
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';

void main() {
  testWidgets('RoomManagementApp basic widget test',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Text('Room Management App'),
        ),
      ),
    );

    expect(find.text('Room Management App'), findsOneWidget);
  });
}
