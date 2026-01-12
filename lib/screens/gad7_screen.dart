import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class Gad7Screen extends StatefulWidget {
  const Gad7Screen({super.key});

  @override
  State<Gad7Screen> createState() => _Gad7ScreenState();
}

class _Gad7ScreenState extends State<Gad7Screen> {
  final List<String> _questions = [
    'Feeling nervous, anxious, or on edge',
    'Not being able to stop or control worrying',
    'Worrying too much about different things',
    'Trouble relaxing',
    'Being so restless that it is hard to sit still',
    'Becoming easily annoyed or irritable',
    'Feeling afraid as if something awful might happen',
  ];

  final List<int?> _answers = List<int?>.filled(7, null);
  bool _submitting = false;

  int get _totalScore {
    return _answers.fold(0, (sum, val) => sum + (val ?? 0));
  }

  String get _anxietyLevel {
    final score = _totalScore;
    if (score <= 4) return 'Minimal Anxiety';
    if (score <= 9) return 'Mild Anxiety';
    if (score <= 14) return 'Moderate Anxiety';
    return 'Severe Anxiety';
  }

  Future<void> _submitTest() async {
    if (_answers.contains(null)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please answer all questions')),
      );
      return;
    }

    setState(() {
      _submitting = true;
    });

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('tests')
        .add({
      'type': 'GAD-7',
      'score': _totalScore,
      'level': _anxietyLevel,
      'answers': _answers,
      'createdAt': Timestamp.now(),
    });

    if (!mounted) return;

    setState(() {
      _submitting = false;
    });

    _showResultDialog();
  }

  void _showResultDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Your Anxiety Result'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _anxietyLevel,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 12),
            Text('Score: $_totalScore / 21'),
            const SizedBox(height: 12),
            const Text(
              'This is a screening result, not a diagnosis.',
              style: TextStyle(fontSize: 12),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0E1628),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0E1628),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'Anxiety Test (GAD-7)',
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Over the last 2 weeks, how often have you been bothered by the following problems?',
            style: TextStyle(color: Color(0xFFA8B2D1)),
          ),
          const SizedBox(height: 20),

          for (int i = 0; i < _questions.length; i++)
            _questionCard(i),

          const SizedBox(height: 30),

          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF4FD1C5),
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            onPressed: _submitting ? null : _submitTest,
            child: _submitting
                ? const CircularProgressIndicator(
              color: Color(0xFF0E1628),
            )
                : const Text(
              'Submit Test',
              style: TextStyle(color: Color(0xFF0E1628)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _questionCard(int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF17223B),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${index + 1}. ${_questions[index]}',
            style: const TextStyle(
              color: Color(0xFFE6EAF2),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),

          for (int val = 0; val <= 3; val++)
            RadioListTile<int>(
              value: val,
              groupValue: _answers[index],
              onChanged: (v) {
                setState(() {
                  _answers[index] = v;
                });
              },
              activeColor: const Color(0xFF4FD1C5),
              title: Text(
                _optionText(val),
                style: const TextStyle(color: Color(0xFFA8B2D1)),
              ),
            ),
        ],
      ),
    );
  }

  String _optionText(int value) {
    switch (value) {
      case 0:
        return 'Not at all';
      case 1:
        return 'Several days';
      case 2:
        return 'More than half the days';
      case 3:
        return 'Nearly every day';
      default:
        return '';
    }
  }
}
