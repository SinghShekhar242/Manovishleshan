import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';


import 'screens/onboarding_screen.dart';
import 'screens/login_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/home_screen.dart';
import 'screens/diary_screen.dart';
import 'screens/diary_screen.dart';
import 'screens/diary_history_screen.dart';
import 'screens/test_screen.dart';
import 'screens/test_result_screen.dart';
import 'screens/report_screen.dart';
import 'screens/dashboard_screen.dart';

// import 'screens/test_select_screen.dart';
// import 'screens/gad7_screen.dart';
// import 'screens/phq9_screen.dart';
import 'screens/mental_check_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'screens/chatbot_screen.dart';
import 'screens/diary_analysis_screen.dart';
import 'utils/notification_service.dart';
// import 'firebase_options.dart';

import 'package:provider/provider.dart';
import 'localization/language_provider.dart';
import 'screens/language_select_screen.dart';
import 'screens/doctor_appointment_screen.dart';









void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp();   // ✅ ADD THIS BACK
  await NotificationService.init();

  runApp(
    ChangeNotifierProvider(
      create: (_) => LanguageProvider()..loadLang(),
      child: const MentalHealthApp(),
    ),
  );
}





class MentalHealthApp extends StatelessWidget {
  const MentalHealthApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'MindCare',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0E1628),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF0E1628),
          elevation: 0,
          iconTheme: IconThemeData(color: Colors.white),
          titleTextStyle: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        textTheme: const TextTheme(
          bodyMedium: TextStyle(color: Color(0xFFE6EAF2)),
          bodySmall: TextStyle(color: Color(0xFFA8B2D1)),
        ),
        useMaterial3: true,
      ),


      // 🔥 THIS SOLVES THE BLACK SCREEN
      home: Builder(
        builder: (context) {
          final lang = context.watch<LanguageProvider>().lang;

          if (lang.isEmpty) {
            return const LanguageSelectScreen();
          }

          return StreamBuilder<User?>(
            stream: FirebaseAuth.instance.authStateChanges(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                );
              }

              if (snapshot.hasData) {
                return const HomeScreen();
              }

              return const OnboardingScreen();
            },
          );
        },
      ),

      routes: {
        '/login': (context) => const LoginScreen(),
        '/signup': (context) => const SignupScreen(),
        '/home': (context) => const HomeScreen(),
        '/diary': (context) => const DiaryScreen(),
        '/diary-history': (context) => const DiaryHistoryScreen(),
        '/test': (context) => const TestScreen(),
        '/test-result': (context) => const TestResultScreen(),
        '/report': (context) => const ReportScreen(),
        // '/chat': (context) => const ChatScreen(),
        // '/tests': (context) => const TestSelectScreen(),
        // '/gad7': (context) => const Gad7Screen(),
        // '/phq9': (context) => const Phq9Screen(),
        '/mental-check': (context) => const MentalCheckScreen(),
        '/chat': (context) => const ChatbotScreen(),
        '/diary-analysis': (context) => const DiaryAnalysisScreen(),
        '/dashboard': (context) => const DashboardScreen(),
        '/doctor': (context) => const DoctorAppointmentScreen(),












      },
    );
  }
}
