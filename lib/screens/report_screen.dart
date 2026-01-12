import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  bool _loading = true;
  int _daysWritten = 0;
  String _summaryMessage = '';

  @override
  void initState() {
    super.initState();
    _loadReport();
  }

  Future<void> _loadReport() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final userRef =
    FirebaseFirestore.instance.collection('users').doc(user.uid);

    final diarySnapshot = await userRef.collection('diary').get();
    final daysWritten = diarySnapshot.docs.length;

    String message;
    if (daysWritten >= 13) {
      message =
      'You showed strong consistency in reflecting on your days.\nThis indicates self-awareness and commitment.';
    } else if (daysWritten >= 8) {
      message =
      'You reflected regularly, though some days were missed.\nThis is still meaningful progress.';
    } else {
      message =
      'You reflected on a few days.\nEven small steps toward awareness matter.';
    }

    setState(() {
      _daysWritten = daysWritten;
      _summaryMessage = message;
      _loading = false;
    });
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
          'Your 15-Day Report',
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: _loading
          ? const Center(
        child: CircularProgressIndicator(
          color: Color(0xFF4FD1C5),
        ),
      )
          : SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sectionTitle('Overview'),
            _infoCard(
              'Days Reflected',
              '$_daysWritten / 15',
            ),
            const SizedBox(height: 20),
            _sectionTitle('Reflection Summary'),
            _textCard(_summaryMessage),
            const SizedBox(height: 30),
            _sectionTitle('Important Note'),
            _textCard(
              'This report is based on self-reflection and assessments.\n'
                  'It is not a medical diagnosis.\n\n'
                  'If you feel overwhelmed, consider reaching out to a mental health professional.',
            ),
          ],
        ),
      ),
    );
  }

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

  Widget _infoCard(String label, String value) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF17223B),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(color: Color(0xFFA8B2D1)),
          ),
          Text(
            value,
            style: const TextStyle(
              color: Color(0xFF4FD1C5),
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _textCard(String text) {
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
}
