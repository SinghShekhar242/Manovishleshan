import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../localization/translate.dart';

class HomeDesign extends StatelessWidget {
  final int daysReflected;
  final int totalDays;
  final String lastEntryText;

  const HomeDesign({
    super.key,
    required this.daysReflected,
    required this.totalDays,
    required this.lastEntryText,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _WelcomeSection(),
          const SizedBox(height: 28),
          const _MascotSection(),
          const SizedBox(height: 28),
          const _PrimaryActionsSection(),
          const _MentalHealthActivity(),
          const SizedBox(height: 32),

          _DashboardSection(
            daysReflected: daysReflected,
            totalDays: totalDays,
            lastEntryText: lastEntryText,
          ),

          const SizedBox(height: 32),
          const _AboutSection(),
          const SizedBox(height: 28),
          const _FeaturesSection(),
          const SizedBox(height: 40),
          const _ClosingMessage(),
          const SizedBox(height: 30),
        ],
      ),
    );
  }
}

/* -----------------------------------------------------
   WELCOME
----------------------------------------------------- */

class _WelcomeSection extends StatelessWidget {
  const _WelcomeSection();

  String _greeting(BuildContext context) {
    final hour = DateTime.now().hour;

    if (hour >= 5 && hour < 12) {
      return t(context, "good_morning");
    } else if (hour >= 12 && hour < 17) {
      return t(context, "good_afternoon");
    } else if (hour >= 17 && hour < 21) {
      return t(context, "good_evening");
    } else {
      return t(context, "good_night");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _greeting(context),
          style: const TextStyle(
            fontSize: 22,
            color: Color(0xFFE6EAF2),
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          t(context, "welcome_to_app"),
          style: const TextStyle(
            fontSize: 26,
            color: Color(0xFFE6EAF2),
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          t(context, "welcome_subtitle"),
          style: const TextStyle(
            fontSize: 15,
            height: 1.5,
            color: Color(0xFFA8B2D1),
          ),
        ),
      ],
    );
  }
}

/* -----------------------------------------------------
   MASCOT
----------------------------------------------------- */

class _MascotSection extends StatelessWidget {
  const _MascotSection();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 140,
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFF17223B),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFF4FD1C5).withOpacity(0.3),
        ),
      ),
      child: Center(
        child: Text(
          t(context, "mascot_text"),
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Color(0xFF7AA2F7),
            fontSize: 14,
          ),
        ),
      ),
    );
  }
}

/* -----------------------------------------------------
   PRIMARY ACTIONS
----------------------------------------------------- */

class _PrimaryActionsSection extends StatelessWidget {
  const _PrimaryActionsSection();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          t(context, "what_today"),
          style: const TextStyle(
            fontSize: 20,
            color: Color(0xFFE6EAF2),
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 16),

        _ActionCard(
          icon: Icons.psychology_alt,
          title: t(context, "mental_check_title"),
          description: t(context, "mental_check_desc"),
          onTap: () {
            Navigator.pushNamed(context, '/mental-check');
          },
        ),

        const SizedBox(height: 14),

        _ActionCard(
          icon: Icons.book_outlined,
          title: t(context, "write_diary_title"),
          description: t(context, "write_diary_desc"),
          onTap: () {
            Navigator.pushNamed(context, '/diary');
          },
        ),
      ],
    );
  }
}

class _ActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final VoidCallback onTap;

  const _ActionCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF17223B),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Icon(icon, color: const Color(0xFF4FD1C5), size: 28),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                        color: Color(0xFFE6EAF2),
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      )),
                  const SizedBox(height: 6),
                  Text(description,
                      style: const TextStyle(
                        color: Color(0xFFA8B2D1),
                        fontSize: 13,
                      )),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/* -----------------------------------------------------
   DASHBOARD
----------------------------------------------------- */

class _DashboardSection extends StatelessWidget {
  final int daysReflected;
  final int totalDays;
  final String lastEntryText;

  const _DashboardSection({
    required this.daysReflected,
    required this.totalDays,
    required this.lastEntryText,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          t(context, "your_progress"),
          style: const TextStyle(
            fontSize: 20,
            color: Color(0xFFE6EAF2),
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF17223B),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              _DashboardRow(
                label: t(context, "days_written"),
                value: '$daysReflected / $totalDays',
              ),
              _DashboardRow(
                label: t(context, "last_entry"),
                value: lastEntryText,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DashboardRow extends StatelessWidget {
  final String label;
  final String value;

  const _DashboardRow({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Color(0xFFA8B2D1))),
          Text(value,
              style: const TextStyle(
                color: Color(0xFF4FD1C5),
                fontWeight: FontWeight.w600,
              )),
        ],
      ),
    );
  }
}

/* -----------------------------------------------------
   MENTAL ACTIVITY
----------------------------------------------------- */

class _MentalHealthActivity extends StatelessWidget {
  const _MentalHealthActivity();

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return const SizedBox();

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('mental_checks')
          .orderBy('createdAt', descending: true)
          .limit(1)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return _infoCard(t(context, "no_mental_check"));
        }

        final data = snapshot.data!.docs.first;
        final overall = data['overall'];

        return _infoCard(
          "${t(context, "latest_score")} $overall%\n${t(context, "tap_anytime")}",
        );
      },
    );
  }

  Widget _infoCard(String text) {
    return Container(
      margin: const EdgeInsets.only(top: 24),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF17223B),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(text,
          style: const TextStyle(
            color: Color(0xFFA8B2D1),
            height: 1.5,
          )),
    );
  }
}

/* -----------------------------------------------------
   ABOUT / FEATURES / CLOSING
----------------------------------------------------- */

class _AboutSection extends StatelessWidget {
  const _AboutSection();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF17223B),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        t(context, "about_text"),
        style: const TextStyle(color: Color(0xFFA8B2D1), height: 1.6),
      ),
    );
  }
}

class _FeaturesSection extends StatelessWidget {
  const _FeaturesSection();

  @override
  Widget build(BuildContext context) {
    return Text(
      t(context, "tagline"),
      style: const TextStyle(color: Color(0xFFA8B2D1), fontSize: 14),
    );
  }
}

class _ClosingMessage extends StatelessWidget {
  const _ClosingMessage();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        t(context, "closing_text"),
        textAlign: TextAlign.center,
        style: const TextStyle(color: Color(0xFFA8B2D1), height: 1.6),
      ),
    );
  }
}
