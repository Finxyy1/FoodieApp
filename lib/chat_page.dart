import 'package:flutter/material.dart';
import 'api_service.dart';

class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  _ChatPageState createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<Map<String, dynamic>> _messages = [];
  bool _isTyping = false;

  // Warna tema makanan modern
  static const Color _bgColor = Color(0xFFFFF8F0);
  static const Color _primaryOrange = Color(0xFFFF6B35);
  static const Color _accentGold = Color(0xFFFFB347);
  static const Color _accentRed = Color(0xFFE84855);
  static const Color _accentGreen = Color(0xFF2D936C);
  static const Color _textDark = Color(0xFF2D2D2D);
  static const Color _textLight = Color(0xFF8E8E93);
  static const Color _cardColor = Color(0xFFFFFFFF);
  static const Color _borderSubtle = Color(0xFFEEE6DD);

  void _sendMessage() async {
    final userMsg = _controller.text.trim();
    if (userMsg.isEmpty) return;

    setState(() {
      _messages.add({"text": userMsg, "isUser": true});
      _isTyping = true;
    });
    _controller.clear();
    _scrollToBottom();

    try {
      // Panggil API NLP dari python
      String botRes = await ApiService().askChatbot(userMsg);

      // Cek apakah widget masih di mount sebelum memanggil setState
      if (mounted) {
        setState(() {
          _messages.add({"text": botRes, "isUser": false});
          _isTyping = false;
        });
        _scrollToBottom();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _messages.add({"text": "Gagal mendapatkan respons.", "isUser": false});
          _isTyping = false;
        });
        _scrollToBottom();
      }
    }
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  // Widget chat bubble modern
  Widget _buildChatBubble(String text, bool isUser) {
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.78,
        ),
        margin: const EdgeInsets.symmetric(vertical: 5),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          gradient: isUser
              ? const LinearGradient(
                  colors: [Color(0xFFFF6B35), Color(0xFFFF8F5E)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : null,
          color: isUser ? null : _cardColor,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: isUser ? const Radius.circular(18) : const Radius.circular(4),
            bottomRight: isUser ? const Radius.circular(4) : const Radius.circular(18),
          ),
          border: isUser ? null : Border.all(color: _borderSubtle, width: 1),
          boxShadow: [
            BoxShadow(
              color: isUser
                  ? _primaryOrange.withValues(alpha: 0.2)
                  : Colors.black.withValues(alpha: 0.04),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Label pengirim
            Text(
              isUser ? "Kamu" : "🍳 Chef Bot",
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: isUser ? Colors.white.withValues(alpha: 0.7) : _primaryOrange,
              ),
            ),
            const SizedBox(height: 4),
            // Isi pesan
            Text(
              text,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: isUser ? Colors.white : _textDark,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Widget tampilan kosong saat belum ada pesan
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Ikon chatbot modern
          Container(
            width: 88,
            height: 88,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [_primaryOrange.withValues(alpha: 0.15), _accentGold.withValues(alpha: 0.15)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: const Center(
              child: Text("🍳", style: TextStyle(fontSize: 42)),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            "Chef Bot",
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 20,
              color: _textDark,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "Tanya apa saja tentang\nmakanan & kuliner! 🍽",
            textAlign: TextAlign.center,
            style: TextStyle(
              color: _textLight,
              fontWeight: FontWeight.w500,
              fontSize: 14,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 24),
          // Suggestion chips
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              _buildSuggestionChip("Resep populer"),
              _buildSuggestionChip("Tips memasak"),
              _buildSuggestionChip("Makanan sehat"),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSuggestionChip(String text) {
    return GestureDetector(
      onTap: () {
        _controller.text = text;
        _sendMessage();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: _cardColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: _primaryOrange.withValues(alpha: 0.3), width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Text(
          text,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 13,
            color: _primaryOrange,
          ),
        ),
      ),
    );
  }

  // Widget indikator typing modern
  Widget _buildTypingIndicator() {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: _cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _borderSubtle, width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                color: _primaryOrange,
                strokeWidth: 2,
              ),
            ),
            const SizedBox(width: 10),
            Text(
              "Chef Bot sedang mengetik...",
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 12,
                color: _textLight,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFFF6B35), Color(0xFFFF8F5E)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(
                    color: _primaryOrange.withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Center(
                child: Text("🍳", style: TextStyle(fontSize: 18)),
              ),
            ),
            const SizedBox(width: 12),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Chef Bot",
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: _textDark),
                ),
                Text(
                  "Online • Siap membantu",
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: _accentGreen),
                ),
              ],
            ),
          ],
        ),
        backgroundColor: _bgColor,
        foregroundColor: _textDark,
        elevation: 0,
        scrolledUnderElevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: _borderSubtle),
        ),
      ),
      body: Column(
        children: [
          // Area pesan
          Expanded(
            child: _messages.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(16),
                    itemCount: _messages.length,
                    itemBuilder: (context, index) {
                      final msg = _messages[index];
                      final isUser = msg['isUser'] as bool;
                      return _buildChatBubble(msg['text'] ?? '', isUser);
                    },
                  ),
          ),

          // Typing indicator
          if (_isTyping) _buildTypingIndicator(),

          // Area input
          Container(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 16),
            decoration: BoxDecoration(
              color: _bgColor,
              border: Border(
                top: BorderSide(color: _borderSubtle, width: 1),
              ),
            ),
            child: Row(
              children: [
                // Input field modern
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: _cardColor,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: _borderSubtle, width: 1),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.03),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: TextField(
                      controller: _controller,
                      style: const TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: 14,
                        color: _textDark,
                      ),
                      decoration: const InputDecoration(
                        hintText: "Tanya tentang makanan...",
                        hintStyle: TextStyle(
                          color: _textLight,
                          fontWeight: FontWeight.w500,
                        ),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 14,
                        ),
                      ),
                      onSubmitted: (_) => _sendMessage(),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                // Tombol kirim modern
                GestureDetector(
                  onTap: _sendMessage,
                  child: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFF6B35), Color(0xFFFF8F5E)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: _primaryOrange.withValues(alpha: 0.3),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.send_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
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