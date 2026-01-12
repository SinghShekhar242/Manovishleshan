import 'package:flutter/material.dart';

class TestResultScreen extends StatelessWidget {
  const TestResultScreen({super.key});

  String _level(int score) {
    if (score <= 2) return 'Low';
    if (score <= 5) return 'Moderate';
    return 'High';
  }

  @override
  Widget build(BuildContext context) {
    final Map<String, int> scores =
    ModalRoute.of(context)!.settings.arguments as Map<String, int>;

    return Scaffold(
      backgroundColor: const Color(0xFF0E1628),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0E1628),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'Your Results',
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Assessment Summary',
              style: TextStyle(
                color: Color(0xFFE6EAF2),
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),
            _resultTile('Anxiety', _level(scores['anxiety']!)),
            _resultTile('Depression', _level(scores['depression']!)),
            _resultTile('PTSD', _level(scores['ptsd']!)),
            const SizedBox(height: 30),
            const Text(
              'This assessment is not a diagnosis.\nIt is meant to help you understand patterns and encourage reflection.',
              style: TextStyle(
                color: Color(0xFFA8B2D1),
                height: 1.6,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _resultTile(String title, String level) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF17223B),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Color(0xFFE6EAF2),
              fontSize: 16,
            ),
          ),
          Text(
            level,
            style: const TextStyle(
              color: Color(0xFF4FD1C5),
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
