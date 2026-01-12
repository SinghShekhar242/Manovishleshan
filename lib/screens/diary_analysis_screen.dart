import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../utils/diary_analyzer.dart';

class DiaryAnalysisScreen extends StatelessWidget {
  const DiaryAnalysisScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return const SizedBox();

    return Scaffold(
      backgroundColor: const Color(0xFF0E1628),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0E1628),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'Diary Insights',
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .collection('diary')
            .orderBy('timestamp', descending: true)
            .limit(15)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(
                color: Color(0xFF4FD1C5),
              ),
            );
          }

          final docs = snapshot.data!.docs;
          if (docs.isEmpty) {
            return const Center(
              child: Text(
                'No diary entries yet.',
                style: TextStyle(color: Color(0xFFA8B2D1)),
              ),
            );
          }

          final entries = docs
              .map((d) => (d['text'] ?? '').toString())
              .toList();

          final result = DiaryAnalyzer.analyze(entries);

          return Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _title('What your diary shows'),
                const SizedBox(height: 16),

                _card('Stress-related days', result.stress),
                _card('Sad / low mood days', result.sadness),
                _card('Anxious moments', result.anxiety),
                _card('Positive moments', result.positivity),

                const SizedBox(height: 30),

                _title('Gentle insight'),
                const SizedBox(height: 10),
                _infoText(_summary(result)),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _title(String text) {
    return Text(
      text,
      style: const TextStyle(
        color: Color(0xFFE6EAF2),
        fontSize: 20,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _card(String label, int value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF17223B),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: const TextStyle(color: Color(0xFFE6EAF2))),
          Text(
            value.toString(),
            style: const TextStyle(
              color: Color(0xFF4FD1C5),
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoText(String text) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF17223B),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Color(0xFFA8B2D1),
          height: 1.6,
        ),
      ),
    );
  }

  String _summary(DiaryAnalysisResult r) {
    if (r.stress > r.positivity) {
      return 'तुमच्या लिखाणात ताणाचे संकेत जास्त दिसत आहेत.\n'
          'थोडा आराम, श्वासोच्छवास आणि स्वतःसाठी वेळ घेणं उपयोगी ठरू शकतं.';
    }

    if (r.positivity >= r.stress && r.positivity >= r.sadness) {
      return 'तुमच्या डायरीत अनेक सकारात्मक क्षण दिसतात 🌱\n'
          'हे खूप चांगलं आहे. ही सवय जपा.';
    }

    return 'तुमचं लिखाण वेगवेगळ्या भावना दर्शवत आहे.\n'
        'हळूहळू स्वतःकडे लक्ष देत राहा.';
  }
}
