import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';

class GvtexChatWidget extends StatefulWidget {
  const GvtexChatWidget({super.key});

  @override
  State<GvtexChatWidget> createState() => _GvtexChatWidgetState();
}

class _GvtexChatWidgetState extends State<GvtexChatWidget> {
  static const Color _burgundy = Color(0xFF78152F);
  static const Color _gold = Color(0xFFC58B35);

  bool _open = false;
  bool _expanded = false;
  bool _sending = false;
  final _ctrl = TextEditingController();
  final _scrollCtrl = ScrollController();

  final List<({bool isUser, String text})> _messages = [
    (
      isUser: false,
      text:
          "👋 Hello! Welcome to GVTex!\n\nWe're happy to help you with your shopping. Ask us anything about our products, orders, delivery or recommendations."
    ),
  ];

  static const List<String> _suggestions = [
    'How can I track my order?',
    'What is your delivery time?',
    'Do you offer free delivery?',
    'Can you recommend a product?',
    'What payment methods are accepted?',
  ];

  @override
  void dispose() {
    _ctrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _send(String text) async {
    final q = text.trim();
    if (q.isEmpty || _sending) return;
    _ctrl.clear();
    setState(() {
      _messages.add((isUser: true, text: q));
      _sending = true;
    });
    _scrollToBottom();
    try {
      final reply = await ApiService.sendChatMessage(q);
      if (!mounted) return;
      setState(() {
        _messages.add((isUser: false, text: reply));
        _sending = false;
      });
      _scrollToBottom();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _messages.add((
          isUser: false,
          text:
              'Could not reach server. Call/WhatsApp us at +91 6300868164.'
        ));
        _sending = false;
      });
      _scrollToBottom();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_open) {
      return FloatingActionButton(
        onPressed: () => setState(() => _open = true),
        backgroundColor: _burgundy,
        foregroundColor: _gold,
        shape: const CircleBorder(
          side: BorderSide(color: _gold, width: 1.5),
        ),
        child: const Icon(Icons.chat_bubble_outline, size: 26),
      );
    }

    final screenW = MediaQuery.of(context).size.width;
    final screenH = MediaQuery.of(context).size.height;
    final w = _expanded
        ? (screenW > 700 ? 620.0 : screenW * 0.94)
        : (screenW > 460 ? 380.0 : screenW * 0.92);
    final h = _expanded
        ? (screenH > 680 ? 580.0 : screenH * 0.82)
        : (screenH > 600 ? 500.0 : screenH * 0.75);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      width: w,
      height: h,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: _gold.withOpacity(0.45), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.18),
            blurRadius: 28,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            color: _burgundy,
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 16,
                  backgroundColor: _gold,
                  child: Icon(Icons.support_agent,
                      color: Colors.white, size: 18),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'GVTex Assistant',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                        ),
                      ),
                      Row(
                        children: [
                          Icon(Icons.circle,
                              color: Colors.greenAccent, size: 8),
                          SizedBox(width: 5),
                          Text(
                            'Online • Ready to help',
                            style:
                                TextStyle(color: Colors.white70, fontSize: 11),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => setState(() => _expanded = !_expanded),
                  icon: Icon(
                    _expanded ? Icons.close_fullscreen : Icons.open_in_full,
                    color: Colors.white,
                    size: 18,
                  ),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
                const SizedBox(width: 12),
                IconButton(
                  onPressed: () => setState(() => _open = false),
                  icon: const Icon(Icons.close, color: Colors.white, size: 20),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
          ),

          // Messages
          Expanded(
            child: Container(
              color: const Color(0xFFFAF8F3),
              child: ListView.builder(
                controller: _scrollCtrl,
                padding: const EdgeInsets.all(16),
                itemCount: _messages.length,
                itemBuilder: (context, idx) {
                  final m = _messages[idx];
                  return Align(
                    alignment:
                        m.isUser ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 10),
                      constraints: BoxConstraints(maxWidth: w * 0.78),
                      decoration: BoxDecoration(
                        color: m.isUser ? _burgundy : Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: m.isUser
                            ? null
                            : Border.all(color: AppTheme.mutedBeige),
                      ),
                      child: Text(
                        m.text,
                        style: TextStyle(
                          color: m.isUser ? Colors.white : AppTheme.textPrimary,
                          fontSize: 13,
                          height: 1.45,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),

          // Suggested Questions
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _suggestions
                    .map(
                      (s) => Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ActionChip(
                          label: Text(s, style: const TextStyle(fontSize: 11.5)),
                          backgroundColor: const Color(0xFFFAF8F3),
                          side: const BorderSide(color: AppTheme.mutedBeige),
                          onPressed: () => _send(s),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
          ),

          if (_sending)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 4),
              child: Text('GVTex Assistant is typing...',
                  style: TextStyle(fontSize: 11, color: Colors.black54)),
            ),

          // Input
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _ctrl,
                    onSubmitted: _send,
                    decoration: InputDecoration(
                      hintText: 'Ask anything...',
                      filled: true,
                      fillColor: const Color(0xFFFAF8F3),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 10),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: const BorderSide(color: AppTheme.mutedBeige),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: const BorderSide(color: AppTheme.mutedBeige),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                CircleAvatar(
                  backgroundColor: _burgundy,
                  child: IconButton(
                    onPressed: () => _send(_ctrl.text),
                    icon: const Icon(Icons.send, color: Colors.white, size: 18),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
