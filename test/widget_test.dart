// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mini_jira/main.dart' as app;

void main() {
  testWidgets('App launches', (WidgetTester tester) async {
    await tester.pumpWidget(
      const app.MiniJiraApp(home: Text('Mini Jira is running')),
    );

    expect(find.text('Mini Jira is running'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
