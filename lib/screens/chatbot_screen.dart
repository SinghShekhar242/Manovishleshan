import 'package:flutter/material.dart';

class ChatbotScreen extends StatefulWidget {
  const ChatbotScreen({super.key});

  @override
  State<ChatbotScreen> createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends State<ChatbotScreen> {
  final TextEditingController _controller = TextEditingController();

  final List<Map<String, String>> _messages = [
    {
      'sender': 'bot',
      'text':
      'नमस्कार 🌱\nमी Mano आहे.\nतुमचं मन मोकळं करण्यासाठी इथे आहे.\nआज कसं वाटत आहे?',
    },
  ];

  void _sendMessage() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _messages.add({'sender': 'user', 'text': text});
      _controller.clear();
    });

    _botReply(text);
  }

  void _botReply(String userMessage) {
    String reply = _generateReply(userMessage);

    Future.delayed(const Duration(milliseconds: 600), () {
      setState(() {
        _messages.add({'sender': 'bot', 'text': reply});
      });
    });
  }

  String _generateReply(String message) {
    final msg = message.toLowerCase();

    if (msg.contains('दुःख') || msg.contains('वाईट') || msg.contains('उदास')) {
      return 'तुम्ही असं वाटत असल्याचं सांगितलं, ते खूप महत्त्वाचं आहे 💙\nथोडं अधिक सांगाल का?';
    }

    if (msg.contains('ताण') || msg.contains('stress') || msg.contains('थकलो')) {
      return 'ताण जाणवणं अगदी नैसर्गिक आहे 🌿\nआज काही गोष्ट जास्त कठीण वाटली का?';
    }

    if (msg.contains('भीती') || msg.contains('anxiety')) {
      return 'भीती वाटणं सोपं नसतं.\nआपण हळूहळू याबद्दल बोलू शकतो.';
    }

    if (msg.contains('आनंद') || msg.contains('छान')) {
      return 'हे ऐकून आनंद झाला 😊\nआज असं छान कशामुळे वाटलं?';
    }

    return 'मी तुमचं ऐकत आहे 🌱\nमनात जे आहे ते मोकळेपणाने लिहा.';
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
          'Mano – Chat',
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                final isUser = msg['sender'] == 'user';

                return Align(
                  alignment:
                  isUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    padding: const EdgeInsets.all(14),
                    constraints: const BoxConstraints(maxWidth: 260),
                    decoration: BoxDecoration(
                      color: isUser
                          ? const Color(0xFF4FD1C5)
                          : const Color(0xFF17223B),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      msg['text']!,
                      style: TextStyle(
                        color: isUser
                            ? const Color(0xFF0E1628)
                            : const Color(0xFFE6EAF2),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: 'इथे लिहा...',
                      hintStyle:
                      const TextStyle(color: Color(0xFFA8B2D1)),
                      filled: true,
                      fillColor: const Color(0xFF17223B),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                IconButton(
                  icon: const Icon(Icons.send, color: Color(0xFF4FD1C5)),
                  onPressed: _sendMessage,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
