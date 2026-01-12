import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../utils/report_pdf_generator.dart';

class MentalReportScreen extends StatelessWidget {
  const MentalReportScreen({super.key});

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
          'Mental Health Report',
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .collection('mental_checks')
            .orderBy('createdAt', descending: true)
            .limit(15)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFF4FD1C5)),
            );
          }

          final docs = snapshot.data!.docs;
          if (docs.isEmpty) {
            return const Center(
              child: Text(
                'No mental health data available yet.',
                style: TextStyle(color: Color(0xFFA8B2D1)),
              ),
            );
          }

          final latest = docs.first;
          final overall = latest['overall'];
          final anxiety = latest['anxiety'];
          final depression = latest['depression'];
          final stress = latest['stress'];

          final date = DateFormat('dd MMM yyyy')
              .format(latest['createdAt'].toDate());

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ================= HEADER =================
                _sectionTitle('Mental Health Summary Report'),
                _infoCard(
                  'User ID: ${user.uid.substring(0, 8)}\n'
                      'Duration: Last 15 days\n'
                      'Generated on: $date',
                ),

                const SizedBox(height: 30),

                // ================= OVERALL SCORE =================
                _sectionTitle('Overall Mental Well-Being'),
                Text(
                  '$overall%',
                  style: const TextStyle(
                    color: Color(0xFF4FD1C5),
                    fontSize: 42,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                _subText(
                  'This score reflects your overall emotional well-being '
                      'based on recent self-checks.',
                ),

                const SizedBox(height: 30),

                // ================= INDICATORS =================
                _sectionTitle('Mental Health Indicators'),
                _indicatorRow('Anxiety signs', anxiety),
                _indicatorRow('Depression signs', depression),
                _indicatorRow('Stress levels', stress),

                const SizedBox(height: 30),

                // ================= GUIDANCE =================
                _sectionTitle('What You Can Do Now'),
                _infoCard(_whatToDo(overall)),

                const SizedBox(height: 16),

                // ================= PDF LOCK MESSAGE =================
                if (docs.length < 15)
                  const Padding(
                    padding: EdgeInsets.only(bottom: 12),
                    child: Text(
                      'Complete 15 diary entries to unlock PDF report',
                      style: TextStyle(
                        color: Color(0xFFA8B2D1),
                        fontSize: 13,
                      ),
                    ),
                  ),

                // ================= PDF BUTTON =================
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4FD1C5),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  icon: const Icon(Icons.download, color: Color(0xFF0E1628)),
                  label: const Text(
                    'Download Report (PDF)',
                    style: TextStyle(color: Color(0xFF0E1628)),
                  ),
                  onPressed: docs.length < 15
                      ? null
                      : () async {
                    final file = await ReportPdfGenerator.generate(
                      userId: user.uid.substring(0, 8),
                      overall: overall,
                      anxiety: anxiety,
                      depression: depression,
                      stress: stress,
                      insight: _whatToDo(overall),
                    );

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Report saved to ${file.path}',
                        ),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 30),

                // ================= DISCLAIMER =================
                _sectionTitle('Important Note'),
                _infoCard(
                  'This report is a supportive summary and not a medical diagnosis. '
                      'It is intended to help understand emotional patterns and guide next steps.',
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // =====================================================
  // UI HELPERS
  // =====================================================

  Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        text,
        style: const TextStyle(
          color: Color(0xFFE6EAF2),
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _subText(String text) {
    return Text(
      text,
      style: const TextStyle(
        color: Color(0xFFA8B2D1),
        height: 1.6,
      ),
    );
  }

  Widget _infoCard(String text) {
    return Container(
      width: double.infinity,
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

  Widget _indicatorRow(String label, int value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: const TextStyle(color: Color(0xFFE6EAF2))),
          Text(
            '$value%',
            style: const TextStyle(
              color: Color(0xFF7AA2F7),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // =====================================================
  // LOGIC
  // =====================================================

  String _whatToDo(int overall) {
    if (overall >= 70) {
      return 'Your mental well-being appears fairly balanced 🌱\n\n'
          '• Continue daily journaling\n'
          '• Maintain healthy routines\n'
          '• Use the chatbot when you need to reflect';
    } else if (overall >= 40) {
      return 'Some emotional strain is visible.\n\n'
          '• Write regularly in your diary\n'
          '• Try calming exercises\n'
          '• Talk to someone you trust\n'
          '• Use Mano (chatbot) for support';
    } else {
      return 'Your responses indicate higher emotional distress.\n\n'
          '• Professional support is recommended\n'
          '• Consider booking a doctor appointment\n'
          '• Continue journaling and chatbot support';
    }
  }
}
