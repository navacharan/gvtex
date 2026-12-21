import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';

class GvtexChatWidget extends StatefulWidget {
  const GvtexChatWidget({super.key});

  @override
  State<GvtexChatWidget> createState() => _GvtexChatWidgetState();
}

class _GvtexChatWidgetState extends State<GvtexChatWidget> {
  bool _open = false;
  bool _sending = false;
  final _ctrl = TextEditingController();
  final List<({bool isUser, String text})> _messages = [
    (
      isUser: false,
      text: 'Namaste! Welcome to gvtex. Ask me about products, sizes, delivery, or type your 10-digit phone number to track an order.'
    ),
  ];

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _send(String text) async {
    final q = text.trim();
    if (q.isEmpty || _sending) return;
    _ctrl.clear();
    setState(() {
      _messages.add((isUser: true, text: q));
      _sending = true;
    });
    try {
      final reply = await ApiService.sendChatMessage(q);
      if (!mounted) return;
      setState(() {
        _messages.add((isUser: false, text: reply));
        _sending = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _messages.add((
          isUser: false,
          text: 'Could not reach server. Call/WhatsApp us at +91 8297610921.'
        ));
        _sending = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_open) {
      return FloatingActionButton(
        onPressed: () => setState(() => _open = true),
        backgroundColor: AppTheme.primary,
        foregroundColor: AppTheme.accent,
        shape: const CircleBorder(),
        child: const Icon(Icons.chat_bubble_outline, size: 26),
      );
    }

    return Container(
      width: 340,
      height: 440,
      decoration: BoxDecoration(
        color: AppTheme.background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.accent, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            color: AppTheme.primary,
            child: Row(
              children: [
                const Icon(Icons.support_agent, color: AppTheme.accent),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'gvtex Assistant',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => setState(() => _open = false),
                  icon: const Icon(Icons.close, color: Colors.white, size: 20),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: _messages.length,
              itemBuilder: (context, idx) {
                final m = _messages[idx];
                return Align(
                  alignment:
                      m.isUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 8),
                    constraints: const BoxConstraints(maxWidth: 250),
                    decoration: BoxDecoration(
                      color: m.isUser ? AppTheme.primary : Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: m.isUser
                          ? null
                          : Border.all(color: AppTheme.mutedBeige),
                    ),
                    child: Text(
                      m.text,
                      style: TextStyle(
                        color: m.isUser ? Colors.white : AppTheme.textPrimary,
                        fontSize: 12.5,
                        height: 1.4,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          if (_sending)
            const Padding(
              padding: EdgeInsets.only(bottom: 6),
              child: Text('Typing...', style: TextStyle(fontSize: 11)),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _ctrl,
                    onSubmitted: _send,
                    decoration: const InputDecoration(
                      hintText: 'Ask about sizes, prices...',
                      contentPadding:
                          EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                IconButton(
                  onPressed: () => _send(_ctrl.text),
                  icon: const Icon(Icons.send, color: AppTheme.primary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
