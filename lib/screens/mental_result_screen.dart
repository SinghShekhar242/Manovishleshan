import 'package:flutter/material.dart';

class MentalResultScreen extends StatelessWidget {
  final int anxiety;
  final int depression;
  final int stress;
  final int overall;

  const MentalResultScreen({
    super.key,
    required this.anxiety,
    required this.depression,
    required this.stress,
    required this.overall,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0E1628),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0E1628),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'Your Mental Health Summary',
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sectionTitle('Overall Well-Being'),
            _bigValue('$overall%'),

            const SizedBox(height: 12),
            Text(
              _overallMessage(),
              style: const TextStyle(
                color: Color(0xFFA8B2D1),
                height: 1.6,
              ),
            ),

            const SizedBox(height: 30),

            _sectionTitle('What we noticed'),
            _percentageRow('Anxiety signs', anxiety),
            _percentageRow('Depression signs', depression),
            _percentageRow('Stress levels', stress),

            const SizedBox(height: 30),

            _sectionTitle('What this means'),
            _infoCard(_detailedInsight()),

            const SizedBox(height: 30),

            _sectionTitle('What would help right now'),
            _actionButtons(context),

            const SizedBox(height: 30),

            _sectionTitle('Important note'),
            _infoCard(
              'This check is not a diagnosis.\n'
                  'It is meant to help you understand your emotional state '
                  'and guide you toward supportive actions.',
            ),

            const SizedBox(height: 40),

            Center(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4FD1C5),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 14,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text(
                  'Back to Home',
                  style: TextStyle(
                    color: Color(0xFF0E1628),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /* -----------------------------------------------------
     HELPERS
  ----------------------------------------------------- */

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

  Widget _bigValue(String text) {
    return Text(
      text,
      style: const TextStyle(
        color: Color(0xFF4FD1C5),
        fontSize: 42,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _percentageRow(String label, int value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(color: Color(0xFFE6EAF2)),
          ),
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

  Widget _actionButtons(BuildContext context) {
    return Column(
      children: [
        _actionButton(
          icon: Icons.book_outlined,
          label: 'Write in Diary',
          onTap: () {
            Navigator.pushNamed(context, '/diary');
          },
        ),
        const SizedBox(height: 12),
        _actionButton(
          icon: Icons.chat_bubble_outline,
          label: 'Chat with Mano',
          onTap: () {
            Navigator.pushNamed(context, '/chat');
          },
        ),
        if (overall < 40) ...[
          const SizedBox(height: 12),
          _actionButton(
            icon: Icons.local_hospital,
            label: 'Talk to a Professional',
            highlight: true,
            onTap: () {
              Navigator.pushNamed(context, '/doctor');
            },
          ),
        ],
      ],
    );
  }

  Widget _actionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool highlight = false,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: highlight
              ? const Color(0xFF4FD1C5)
              : const Color(0xFF17223B),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: highlight
                  ? const Color(0xFF0E1628)
                  : const Color(0xFF4FD1C5),
            ),
            const SizedBox(width: 16),
            Text(
              label,
              style: TextStyle(
                color: highlight
                    ? const Color(0xFF0E1628)
                    : const Color(0xFFE6EAF2),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /* -----------------------------------------------------
     CONTENT LOGIC
  ----------------------------------------------------- */

  String _overallMessage() {
    if (overall >= 70) {
      return 'You appear to be coping fairly well overall 🌱\n'
          'There may still be moments of stress, and that’s okay.';
    } else if (overall >= 40) {
      return 'You may be experiencing some emotional strain.\n'
          'With small daily support, things can feel more manageable.';
    } else {
      return 'It seems like you might be feeling overwhelmed.\n'
          'Reaching out for support can make a meaningful difference.';
    }
  }

  String _detailedInsight() {
    if (overall >= 70) {
      return 'Your responses suggest generally balanced mental well-being.\n'
          'Continuing reflection, rest, and self-care can help maintain this.';
    } else if (overall >= 40) {
      return 'Your answers show signs of emotional load.\n'
          'Journaling, talking things through, and calming practices may help.';
    } else {
      return 'Your responses indicate a higher level of distress.\n'
          'Professional guidance, along with daily support, could be beneficial.';
    }
  }
}
