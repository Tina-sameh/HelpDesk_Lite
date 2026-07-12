import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:helpdesk_lite/core/network/dio_client.dart';
import 'package:helpdesk_lite/features/authentication/auth_injection.dart';
import 'package:helpdesk_lite/features/authentication/presentation/pages/login_page.dart';
import 'package:helpdesk_lite/features/authentication/presentation/providers/auth_provider.dart';

void main() {
  testWidgets('Login page renders sign in form', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final dioClient = DioClient(prefs: prefs);
    final authProvider = AuthInjection.createProvider(
      prefs: prefs,
      dioClient: dioClient,
    );

    await tester.pumpWidget(
      ChangeNotifierProvider<AuthProvider>.value(
        value: authProvider,
        child: const MaterialApp(home: LoginPage()),
      ),
    );

    expect(find.text('HelpDesk Lite'), findsOneWidget);
    expect(find.text('Sign In'), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(2));
  });
}
