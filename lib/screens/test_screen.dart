import 'package:flutter/material.dart';

class TestScreen extends StatefulWidget {
  const TestScreen({super.key});

  @override
  State<TestScreen> createState() => _TestScreenState();
}

class _TestScreenState extends State<TestScreen> {
  int _currentIndex = 0;

  final List<Map<String, dynamic>> _questions = [
    {
      'question': 'I feel nervous or anxious without clear reason.',
      'type': 'anxiety',
    },
    {
      'question': 'I struggle to enjoy things I once liked.',
      'type': 'depression',
    },
    {
      'question': 'I have recurring disturbing memories or thoughts.',
      'type': 'ptsd',
    },
    {
      'question': 'I find it hard to relax.',
      'type': 'anxiety',
    },
    {
      'question': 'I feel tired or low most days.',
      'type': 'depression',
    },
  ];

  final Map<String, int> _scores = {
    'anxiety': 0,
    'depression': 0,
    'ptsd': 0,
  };

  void _answer(int value) {
    final type = _questions[_currentIndex]['type'];
    _scores[type] = _scores[type]! + value;

    if (_currentIndex < _questions.length - 1) {
      setState(() {
        _currentIndex++;
      });
    } else {
      Navigator.pushReplacementNamed(
        context,
        '/test-result',
        arguments: _scores,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final q = _questions[_currentIndex];

    return Scaffold(
      backgroundColor: const Color(0xFF0E1628),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0E1628),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'Mental Health Check',
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Question ${_currentIndex + 1} of ${_questions.length}',
              style: const TextStyle(
                color: Color(0xFF7AA2F7),
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              q['question'],
              style: const TextStyle(
                color: Color(0xFFE6EAF2),
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 30),
            _option('Not at all', 0),
            _option('Sometimes', 1),
            _option('Often', 2),
            _option('Almost always', 3),
          ],
        ),
      ),
    );
  }

  Widget _option(String text, int value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      width: double.infinity,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF17223B),
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        onPressed: () => _answer(value),
        child: Text(
          text,
          style: const TextStyle(
            color: Color(0xFFE6EAF2),
            fontSize: 16,
          ),
        ),
      ),
    );
  }
}
