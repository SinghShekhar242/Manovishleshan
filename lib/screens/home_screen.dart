import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../designs/home_design.dart';
import 'mental_report_screen.dart';
import '../localization/translate.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _daysReflected = 0;
  final int _totalDays = 15;
  String _lastEntryText = '';

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final snapshot = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('diary')
        .get();

    final count = snapshot.docs.length;

    String lastEntry = t(context, "no_entries_yet");

    if (count > 0) {
      snapshot.docs.sort(
            (a, b) => b['timestamp'].compareTo(a['timestamp']),
      );

      final diff = DateTime.now()
          .difference(snapshot.docs.first['timestamp'].toDate())
          .inDays;

      if (diff == 0) {
        lastEntry = t(context, "today");
      } else if (diff == 1) {
        lastEntry = t(context, "yesterday");
      } else {
        lastEntry = "$diff ${t(context, "days_ago")}";
      }
    }

    setState(() {
      _daysReflected = count;
      _lastEntryText = lastEntry;
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFF0E1628),

      appBar: AppBar(
        backgroundColor: const Color(0xFF0E1628),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(
          t(context, "app_name"),
          style: const TextStyle(color: Colors.white),
        ),
      ),

      drawer: Drawer(
        backgroundColor: const Color(0xFF0E1628),
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(color: Color(0xFF17223B)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    t(context, "welcome"),
                    style: const TextStyle(
                      color: Color(0xFFA8B2D1),
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    user?.email ?? t(context, "user"),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            _drawerItem(Icons.home, t(context, "home"), () {
              Navigator.pop(context);
            }),

            _drawerItem(Icons.book, t(context, "my_diary"), () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/diary-history');
            }),

            _drawerItem(Icons.psychology, t(context, "mental_health_test"), () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/mental-check');
            }),

            _drawerItem(Icons.insights, t(context, "diary_insights"), () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/diary-analysis');
            }),

            _drawerItem(Icons.insights, t(context, "dashboard"), () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/dashboard');
            }),


            _drawerItem(Icons.analytics, t(context, "report"), () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const MentalReportScreen(),
                ),
              );
            }),

            _drawerItem(Icons.local_hospital, t(context, "doctor_appointment"), () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/doctor');
            }),


            const Divider(color: Color(0xFF2A3555)),

            _drawerItem(Icons.logout, t(context, "logout"), () async {
              await FirebaseAuth.instance.signOut();
              if (!mounted) return;
              Navigator.pushReplacementNamed(context, '/login');
            }),
          ],
        ),
      ),

      body: HomeDesign(
        daysReflected: _daysReflected,
        totalDays: _totalDays,
        lastEntryText: _lastEntryText,
      ),

      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF4FD1C5),
        onPressed: () async {
          await Navigator.pushNamed(context, '/diary');
          _loadDashboardData();
        },
        child: const Icon(Icons.add, color: Color(0xFF0E1628)),
      ),
    );
  }

  Widget _drawerItem(IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: const Color(0xFF4FD1C5)),
      title: Text(title, style: const TextStyle(color: Color(0xFFE6EAF2))),
      onTap: onTap,
    );
  }
}
