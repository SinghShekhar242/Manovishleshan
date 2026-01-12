import 'package:flutter/material.dart';
import 'mental_result_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';


class MentalCheckScreen extends StatefulWidget {
  const MentalCheckScreen({super.key});

  @override
  State<MentalCheckScreen> createState() => _MentalCheckScreenState();
}

class _MentalCheckScreenState extends State<MentalCheckScreen> {
  final List<Map<String, dynamic>> _questions = [
    // Anxiety (0–6)
    {'text': 'I feel nervous or anxious often', 'type': 'anxiety'},
    {'text': 'I find it hard to relax', 'type': 'anxiety'},
    {'text': 'I worry too much about things', 'type': 'anxiety'},

    // Depression (7–13)
    {'text': 'I feel sad or low most days', 'type': 'depression'},
    {'text': 'I have lost interest in things I used to enjoy', 'type': 'depression'},
    {'text': 'I feel tired or low on energy', 'type': 'depression'},

    // Stress / PTSD (14–20)
    {'text': 'I feel overwhelmed by daily life', 'type': 'stress'},
    {'text': 'I get irritated or angry easily', 'type': 'stress'},
    {'text': 'I feel mentally exhausted', 'type': 'stress'},
  ];

  final List<int?> _answers = List<int?>.filled(9, null);
  int _currentIndex = 0;

  void _next() {
    if (_answers[_currentIndex] == null) return;

    if (_currentIndex < _questions.length - 1) {
      setState(() => _currentIndex++);
    } else {
      _calculateResult();
    }
  }
  void _previous() {
    if (_currentIndex > 0) {
      setState(() {
        _currentIndex--;
      });
    }
  }


  Future<void> _calculateResult() async {

    int anxiety = 0;
    int depression = 0;
    int stress = 0;

    for (int i = 0; i < _questions.length; i++) {
      final score = _answers[i] ?? 0;
      final type = _questions[i]['type'];

      if (type == 'anxiety') anxiety += score;
      if (type == 'depression') depression += score;
      if (type == 'stress') stress += score;
    }

    final anxietyPct = (anxiety / 9) * 100;
    final depressionPct = (depression / 9) * 100;
    final stressPct = (stress / 9) * 100;

    final overall =
        100 - ((anxietyPct + depressionPct + stressPct) / 3);

    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('mental_checks')
          .add({
        'overall': overall.round(),
        'anxiety': anxietyPct.round(),
        'depression': depressionPct.round(),
        'stress': stressPct.round(),
        'createdAt': Timestamp.now(),
      });
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => MentalResultScreen(
          anxiety: anxietyPct.round(),
          depression: depressionPct.round(),
          stress: stressPct.round(),
          overall: overall.round(),
        ),
      ),
    );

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
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Question ${_currentIndex + 1} of ${_questions.length}',
              style: const TextStyle(color: Color(0xFFA8B2D1)),
            ),
            const SizedBox(height: 20),
            Text(
              q['text'],
              style: const TextStyle(
                color: Color(0xFFE6EAF2),
                fontSize: 20,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 30),

            for (int i = 0; i < 4; i++)
              RadioListTile<int>(
                value: i,
                groupValue: _answers[_currentIndex],
                onChanged: (v) {
                  setState(() {
                    _answers[_currentIndex] = v;
                  });
                },
                activeColor: const Color(0xFF4FD1C5),
                title: Text(
                  _optionText(i),
                  style: const TextStyle(color: Color(0xFFA8B2D1)),
                ),
              ),

            const Spacer(),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // PREVIOUS BUTTON
                if (_currentIndex > 0)
                  TextButton(
                    onPressed: _previous,
                    child: const Text(
                      'Previous',
                      style: TextStyle(
                        color: Color(0xFFA8B2D1),
                        fontSize: 16,
                      ),
                    ),
                  )
                else
                  const SizedBox(width: 80), // keeps alignment

                // CONTINUE BUTTON
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4FD1C5),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 28,
                      vertical: 14,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  onPressed: _next,
                  child: const Text(
                    'Continue',
                    style: TextStyle(
                      color: Color(0xFF0E1628),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),

          ],
        ),
      ),
    );
  }

  String _optionText(int v) {
    switch (v) {
      case 0:
        return 'Not at all';
      case 1:
        return 'Sometimes';
      case 2:
        return 'Often';
      case 3:
        return 'Almost always';
      default:
        return '';
    }
  }
}
