import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../localization/language_provider.dart';

class LanguageSelectScreen extends StatelessWidget {
  const LanguageSelectScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0E1628),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'Choose Your Language\nभाषा निवडा',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 40),

              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4FD1C5),
                  minimumSize: const Size(double.infinity, 50),
                ),
                onPressed: () async {
                  await context.read<LanguageProvider>().setLang("en");
                  _goNext(context);
                },
                child: const Text(
                  "English",
                  style: TextStyle(color: Color(0xFF0E1628), fontSize: 18),
                ),
              ),

              const SizedBox(height: 16),

              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4FD1C5),
                  minimumSize: const Size(double.infinity, 50),
                ),
                onPressed: () async {
                  await context.read<LanguageProvider>().setLang("mr");
                  _goNext(context);
                },
                child: const Text(
                  "मराठी",
                  style: TextStyle(color: Color(0xFF0E1628), fontSize: 18),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _goNext(BuildContext context) {
    Navigator.pushReplacementNamed(context, '/onboarding');
  }
}
