import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Flutter test environment renders a basic app', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(
        body: Center(child: Text('Seva Vedika test')),
      ),
    ));
    expect(find.text('Seva Vedika test'), findsOneWidget);
  });
}
