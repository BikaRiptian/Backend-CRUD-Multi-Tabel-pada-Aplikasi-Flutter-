import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_applicattion_login_9_5/screens/continue_as_screen.dart' as cont;
import 'package:flutter_applicattion_login_9_5/screens/login_screen.dart' as login;
import 'package:flutter_applicattion_login_9_5/routes.dart';
import 'package:flutter_applicattion_login_9_5/services/api.dart' as api;

void main() {
  testWidgets('Continue to Login and fill form', (WidgetTester tester) async {
    // Inject a mock HTTP client so tests don't perform real network requests
    final mockClient = MockClient((request) async {
      if (request.url.path.contains('/auth/login')) {
        return http.Response(jsonEncode({'token': 'fake-jwt', 'user': {'name': 'tester'}}), 200, headers: {'content-type': 'application/json'});
      }
      // default stub
      return http.Response('[]', 200, headers: {'content-type': 'application/json'});
    });
    api.ApiService.setClient(mockClient);
    await tester.pumpWidget(MaterialApp(
      initialRoute: Routes.continueAs,
      routes: {
        Routes.continueAs: (_) => const cont.ContinueAsScreen(),
        Routes.login: (_) => const login.LoginScreen(role: 'customer'),
      },
    ));

    // tap customer card
    expect(find.text('CUSTOMER'), findsOneWidget);
    await tester.tap(find.text('CUSTOMER'));
    await tester.pumpAndSettle();

    // Should be on Login screen and find Name and Password fields
    expect(find.byType(TextField), findsNWidgets(2));
    await tester.enterText(find.byType(TextField).first, 'tester');
    await tester.enterText(find.byType(TextField).at(1), 'password');
    await tester.pump();

    // Tap sign-in button
    await tester.tap(find.text('SIGN IN'));
    await tester.pumpAndSettle();

    // Reset ApiService client to default to avoid leaking mocks
    api.ApiService.resetClient();
  });
}
