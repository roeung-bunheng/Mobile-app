import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_application_1/app.dart';

void main() {
  testWidgets('student sign-in form validates required fields', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Welcome back'), findsOneWidget);
    final signInButton = find.text('Sign in').last;
    await tester.ensureVisible(signInButton);
    await tester.tap(signInButton);
    await tester.pumpAndSettle();

    expect(find.text('Student ID or email is required'), findsOneWidget);
    expect(find.text('Password is required'), findsOneWidget);
  });

  testWidgets('registration mode shows student account fields', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    await tester.tap(find.text('Register'));
    await tester.pumpAndSettle();

    expect(find.text('Create your account'), findsOneWidget);
    expect(find.text('Full name'), findsOneWidget);
    expect(find.text('Student ID'), findsOneWidget);
    expect(find.text('Email address'), findsOneWidget);
    expect(find.text('Confirm password'), findsOneWidget);
  });

  testWidgets('valid sign-in opens the vegetable storefront', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'student@example.com');
    await tester.enterText(fields.at(1), 'password123');
    final signInButton = find.text('Sign in').last;
    await tester.ensureVisible(signInButton);
    await tester.tap(signInButton);
    await tester.pumpAndSettle();

    expect(find.text('Good food, good mood.'), findsOneWidget);
    expect(find.text('Fresh today'), findsOneWidget);
    expect(find.text('Baby Spinach'), findsOneWidget);
  });

  testWidgets('vegetables can be searched and added to the basket', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'student@example.com');
    await tester.enterText(fields.at(1), 'password123');
    final signInButton = find.text('Sign in').last;
    await tester.ensureVisible(signInButton);
    await tester.tap(signInButton);
    await tester.pumpAndSettle();

    final searchField = find.byType(TextField);
    await tester.ensureVisible(searchField);
    await tester.enterText(searchField, 'spinach');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();

    expect(find.text('Baby Spinach'), findsOneWidget);
    expect(find.text('Broccoli Crowns'), findsNothing);

    final addButton = find.byTooltip('Add Baby Spinach to basket');
    await tester.ensureVisible(addButton);
    await tester.tap(addButton);
    await tester.pumpAndSettle();

    final basketButton = find.byTooltip('View basket');
    await tester.dragUntilVisible(
      basketButton,
      find.byType(CustomScrollView),
      const Offset(0, 250),
    );
    await tester.pumpAndSettle();
    await tester.tap(basketButton);
    await tester.pumpAndSettle();

    expect(find.text('Your basket'), findsOneWidget);
    expect(find.text('Continue to checkout'), findsOneWidget);
    expect(find.text('1 item'), findsOneWidget);
  });
}
