import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_applicattion_login_9_5/screens/continue_as_screen.dart' as cont;
import 'package:flutter_applicattion_login_9_5/routes.dart';

void main() {
  testWidgets('Continue As navigates to Login', (WidgetTester tester) async {
    await tester.pumpWidget(MaterialApp(
      initialRoute: Routes.continueAs,
      routes: {
        Routes.continueAs: (_) => const cont.ContinueAsScreen(),
        Routes.login: (_) => const Scaffold(body: Center(child: Text('LOGIN SCREEN'))),
      },
    ));

    // Ensure we are on ContinueAs screen
    expect(find.text('Continue as'), findsOneWidget);

    // Tap the 'CUSTOMER' card
    final customerFinder = find.text('CUSTOMER');
    expect(customerFinder, findsOneWidget);
    await tester.tap(customerFinder);
    await tester.pumpAndSettle();

    // Verify navigation to Login screen
    expect(find.text('LOGIN SCREEN'), findsOneWidget);
  });
}
