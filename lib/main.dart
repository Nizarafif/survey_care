import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'utils/app_theme.dart';
import 'providers/auth_provider.dart';
import 'providers/survey_provider.dart';
import 'providers/cluster_provider.dart';
import 'providers/notification_provider.dart';
import 'pages/onboarding/onboarding_page.dart';
import 'pages/splash/splash_screen.dart';
import 'pages/auth/login_page.dart';
import 'pages/home/home_page.dart';
import 'pages/admin/admin_dashboard_page.dart';
import 'pages/survey/public_survey_page.dart';
import 'pages/help/help_page.dart';
import 'pages/notifications/notifications_page.dart';
import 'pages/survey/survey_history_page.dart';
import 'pages/qr/qr_scanner_page.dart';
import 'providers/public_user_provider.dart';
import 'pages/auth/public_register_page.dart';

void main() {
  runApp(const PuskesmasCareApp());
}

class PuskesmasCareApp extends StatelessWidget {
  const PuskesmasCareApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => SurveyProvider()),
        ChangeNotifierProvider(create: (_) => ClusterProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
        ChangeNotifierProvider(create: (_) => PublicUserProvider()),
      ],
      child: MaterialApp(
        title: 'Puskesmas Care',
        theme: AppTheme.lightTheme,
        debugShowCheckedModeBanner: false,
        home: const SplashScreen(),
        routes: {
          '/splash': (context) => const SplashScreen(),
          '/onboarding': (context) => const OnboardingPage(),
          '/login': (context) => const LoginPage(),
          '/home': (context) => const HomePage(),
          '/admin': (context) => const AdminDashboardPage(),
          '/survey': (context) => const PublicSurveyPage(),
          '/help': (context) => const HelpPage(),
          '/notifications': (context) => const NotificationsPage(),
          '/survey-history': (context) => const SurveyHistoryPage(),
          '/qr-scanner': (context) => const QRScannerPage(),
          '/register': (context) => const PublicRegisterPage(),
        },
      ),
    );
  }
}
