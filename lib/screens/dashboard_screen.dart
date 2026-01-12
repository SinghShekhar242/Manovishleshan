import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../localization/translate.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return const SizedBox();

    return Scaffold(
      backgroundColor: const Color(0xFF0E1628),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0E1628),
        title: Text(t(context, "dashboard")),
      ),
      body: FutureBuilder(
        future: _loadData(user.uid),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final data = snapshot.data as Map<String, dynamic>;

          return Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _card(
                  context,
                  t(context, "days_written"),
                  "${data['days']} / 15",
                ),
                _card(
                  context,
                  t(context, "last_entry"),
                  data['lastEntry'],
                ),
                _card(
                  context,
                  t(context, "latest_score"),
                  "${data['score']}%",
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<Map<String, dynamic>> _loadData(String uid) async {
    final diarySnap = await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('diary')
        .get();

    final mentalSnap = await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('mental_checks')
        .orderBy('createdAt', descending: true)
        .limit(1)
        .get();

    String lastEntry = "—";
    if (diarySnap.docs.isNotEmpty) {
      lastEntry = "Available";
    }

    int score = 0;
    if (mentalSnap.docs.isNotEmpty) {
      score = mentalSnap.docs.first['overall'];
    }

    return {
      "days": diarySnap.docs.length,
      "lastEntry": lastEntry,
      "score": score,
    };
  }

  Widget _card(BuildContext context, String title, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF17223B),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: const TextStyle(color: Colors.white)),
          Text(value,
              style: const TextStyle(
                color: Color(0xFF4FD1C5),
                fontSize: 18,
                fontWeight: FontWeight.bold,
              )),
        ],
      ),
    );
  }
}
