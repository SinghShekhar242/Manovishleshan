import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class DiaryScreen extends StatefulWidget {
  const DiaryScreen({super.key});

  @override
  State<DiaryScreen> createState() => _DiaryScreenState();
}

class _DiaryScreenState extends State<DiaryScreen> {
  final TextEditingController _controller = TextEditingController();
  bool _isSaving = false;
  bool _canWrite = false;
  bool _checkingStatus = true;

  int _dayNumber = 1;
  String _statusMessage = '';

  @override
  void initState() {
    super.initState();
    _checkDiaryStatus();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _checkDiaryStatus(); // 🔄 re-check every time screen is shown
  }


  Future<void> _checkDiaryStatus() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      if (!mounted) return;
      setState(() {
        _checkingStatus = false;
        _canWrite = false;
        _statusMessage = 'Please log in to write your diary.';
      });
      return;
    }


    setState(() {
      _checkingStatus = true;
    });

    final userRef =
    FirebaseFirestore.instance.collection('users').doc(user.uid);

    final userDoc = await userRef.get();
    Timestamp? startDate = userDoc.data()?['startDate'];

    if (startDate == null) {
      await userRef.set(
        {'startDate': Timestamp.now()},
        SetOptions(merge: true),
      );
      startDate = Timestamp.now();
    }

    final today = DateTime.now();
    final calculatedDay =
        today.difference(startDate.toDate()).inDays + 1;

    if (!mounted) return;
    setState(() {
      _dayNumber = calculatedDay;
    });


    if (_dayNumber > 15) {
      if (!mounted) return;
      setState(() {
        _canWrite = false;
        _checkingStatus = false;
        _statusMessage =
        'You have completed your 15-day reflection journey 🌱';
      });
      return;
    }

    final todayId = _dateId(today);
    final diaryDoc =
    await userRef.collection('diary').doc(todayId).get();

    if (diaryDoc.exists) {
      if (!mounted) return;
      setState(() {
        _canWrite = false;
        _checkingStatus = false;
        _statusMessage =
        'You’ve already reflected for today 🌙\nCome back tomorrow.';
      });
    } else {
      if (!mounted) return;
      setState(() {
        _canWrite = true;
        _checkingStatus = false;
      });

    }
  }


  String _dateId(DateTime date) {
    return date.toIso8601String().substring(0, 10); // yyyy-mm-dd
  }

  Future<void> _saveDiary() async {
    if (_controller.text
        .trim()
        .isEmpty) return;

    setState(() => _isSaving = true);

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final today = DateTime.now();
    final todayId = _dateId(today);

    await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('diary')
        .doc(todayId)
        .set({
      'text': _controller.text.trim(),
      'timestamp': Timestamp.now(),

    });

    setState(() => _isSaving = false);

    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0E1628),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0E1628),
        elevation: 0,
        title: const Text(
          'Today’s Reflection',
          style: TextStyle(color: Color(0xFFE6EAF2)),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: _checkingStatus
            ? const Center(
          child: CircularProgressIndicator(
            color: Color(0xFF4FD1C5),
          ),
        )
            : _canWrite
            ? _writeView()
            : _blockedView(),

      ),
    );
  }

  Widget _writeView() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Day $_dayNumber of 15',
          style: const TextStyle(
            color: Color(0xFF7AA2F7),
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'How was your day?',
          style: TextStyle(
            fontSize: 22,
            color: Color(0xFFE6EAF2),
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: TextField(
            controller: _controller,
            maxLines: null,
            expands: true,
            style: const TextStyle(color: Color(0xFFE6EAF2)),
            decoration: InputDecoration(
              hintText: 'Write freely. This space is just for you.',
              hintStyle: const TextStyle(color: Color(0xFF6C7AA1)),
              filled: true,
              fillColor: const Color(0xFF17223B),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF4FD1C5),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
            ),
            onPressed: _isSaving ? null : _saveDiary,
            child: _isSaving
                ? const SizedBox(
              height: 20,
              width: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Color(0xFF0E1628),
              ),
            )
                : const Text(
              'Save for Tonight',
              style: TextStyle(
                color: Color(0xFF0E1628),
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _blockedView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            'You’ve already reflected for today 🌙',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Color(0xFFE6EAF2),
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Take rest or try something gentle for your mind.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Color(0xFFA8B2D1),
              height: 1.5,
            ),
          ),
          const SizedBox(height: 24),

          // CHATBOT BUTTON
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF4FD1C5),
              padding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 12,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
            ),
            icon: const Icon(Icons.chat, color: Color(0xFF0E1628)),
            label: const Text(
              'Chat with Mano',
              style: TextStyle(color: Color(0xFF0E1628)),
            ),
            onPressed: () {
               TODO: Navigator.pushNamed(context, '/chat');
            },
          ),

          const SizedBox(height: 12),

          // EXERCISE BUTTON
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Color(0xFF4FD1C5)),
              padding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 12,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
            ),
            icon: const Icon(Icons.self_improvement,
                color: Color(0xFF4FD1C5)),
            label: const Text(
              'Try a calming exercise',
              style: TextStyle(color: Color(0xFF4FD1C5)),
            ),
            onPressed: () {
              // TODO: Navigator.pushNamed(context, '/exercise');
            },
          ),
        ],
      ),
    );
  }
}
