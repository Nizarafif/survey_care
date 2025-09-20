// This is a basic Flutter widget test for Puskesmas Care app.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.


import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:survey_care/main.dart';
import 'package:survey_care/providers/auth_provider.dart';
import 'package:survey_care/providers/survey_provider.dart';
import 'package:survey_care/providers/cluster_provider.dart';

void main() {
  testWidgets('Puskesmas Care app smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AuthProvider()),
          ChangeNotifierProvider(create: (_) => SurveyProvider()),
          ChangeNotifierProvider(create: (_) => ClusterProvider()),
        ],
        child: const PuskesmasCareApp(),
      ),
    );

    // Wait for the splash screen to load
    await tester.pump(const Duration(seconds: 4));

    // Verify that we can find the app title
    expect(find.text('Puskesmas Care'), findsOneWidget);
    expect(find.text('Suara Anda, Mutu Kami'), findsOneWidget);
  });

  testWidgets('Login page loads correctly', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AuthProvider()),
          ChangeNotifierProvider(create: (_) => SurveyProvider()),
          ChangeNotifierProvider(create: (_) => ClusterProvider()),
        ],
        child: const PuskesmasCareApp(),
      ),
    );

    // Wait for the splash screen to load
    await tester.pump(const Duration(seconds: 4));

    // Verify that login page elements are present
    expect(find.text('Masuk ke Akun Anda'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Masuk'), findsOneWidget);
  });
}
