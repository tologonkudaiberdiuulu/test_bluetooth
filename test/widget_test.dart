// Smoke test for the home screen.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:test_bluetooth/transfer/home_page.dart';

void main() {
  testWidgets('home shows the find-users button', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: HomePage()));
    await tester.pumpAndSettle();

    expect(find.text('Найти пользователей'), findsOneWidget);
    expect(find.textContaining('Переводы рядом'), findsOneWidget);
  });
}
