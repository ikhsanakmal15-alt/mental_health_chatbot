import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../services/api_service.dart';
import '../../services/tts_service.dart';
import '../../widgets/app_widgets.dart';
import '../../widgets/robot_image.dart';

class ChatScreen extends StatefulWidget {
  /// 'Informasi' atau 'Konsultasi'.
  final String initialService;

  const ChatScreen({super.key, this.initialService = 'Informasi'});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  // ============================================================
  // CONTROLLERS
  // ============================================================

  final TextEditingController controller = TextEditingController();
  final ScrollController scrollController = ScrollController();

  // ============================================================
  // STATE
  // ============================================================

  bool isTyping = false;
  late String selectedService;

  final List<Map<String, dynamic>> messages = [];

  @override
  void initState() {
    super.initState();
    selectedService = widget.initialService;
    TtsService.init(); // siapkan mesin suara lebih awal
  }

  // ============================================================
  // SUGGESTIONS
  // ============================================================

  final List<String> informationSuggestions = [
    "Apa itu stres akademik?",
    "Mengenali tanda-tanda kecemasan",
    "Cara menjaga kesehatan mental",
  ];

  final List<String> consultationSuggestions = [
    "Saya cemas menghadapi ujian 😟",
    "Akhir-akhir ini saya merasa lelah",
    "Saya ingin menceritakan masalah saya",
  ];

  // Tombol saran dinamis dari balasan terakhir chatbot ([[OPSI: ...]])
  List<String> botOptions = [];

  List<String> get activeSuggestions => botOptions.isNotEmpty
      ? botOptions
      : (selectedService == 'Informasi'
          ? informationSuggestions
          : consultationSuggestions);

  void selectService(String service) {
    setState(() {
      selectedService = service;
      botOptions = [];
    });
  }

  // ============================================================
  // SEND MESSAGE
  // ============================================================

  Future<void> sendMessage([String? text]) async {
    final String msg = text ?? controller.text.trim();

    if (msg.isEmpty || isTyping) return;

    setState(() {
      messages.add({
        "sender": "user",
        "text": msg,
      });

      isTyping = true;
      botOptions = [];
    });

    controller.clear();
    scrollToBottom();

    try {
      final reply = await ApiService.sendMessageRich(msg);

      if (!mounted) return;

      setState(() {
        messages.add({
          "sender": "bot",
          "text": reply.text,
        });

        botOptions = reply.options;
        isTyping = false;
      });

      scrollToBottom();

      // Suara dijalankan SETELAH balasan bot tampil.
      _speak(reply.plain);
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isTyping = false;
      });

      debugPrint("Chat Error: $e");
    }
  }

  // ============================================================
  // SCROLL TO BOTTOM
  // ============================================================

  void scrollToBottom() {
    Future.delayed(
      const Duration(milliseconds: 150),
      () {
        if (!mounted) return;

        if (scrollController.hasClients) {
          scrollController.animateTo(
            scrollController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeOut,
          );
        }
      },
    );
  }

  // ============================================================
  // SUARA (TTS)
  // ============================================================

  /// Suara balasan diputar otomatis (tanpa tombol/ikon di tampilan).
  Future<void> _speak(String text) async {
    final result = await TtsService.speak(text);
    if (result == TtsResult.failed) {
      debugPrint('TTS tidak dapat diputar');
    }
  }

  void _newConversation() {
    TtsService.stop();
    setState(() {
      messages.clear();
      botOptions = [];
      isTyping = false;
    });
  }

  // ============================================================
  // AVATAR USER
  // ============================================================

  Widget userAvatar() {
    return Container(
      width: 36,
      height: 36,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: Color(0xFF2B2560),
      ),
      child: const Icon(
        Icons.person_rounded,
        color: AppColors.primaryLight,
        size: 20,
      ),
    );
  }

  // ============================================================
  // CHAT BUBBLE
  // ============================================================

  Widget bubble(String text, bool isUser) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 5),
      constraints: BoxConstraints(
        maxWidth: MediaQuery.of(context).size.width * 0.74,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      decoration: BoxDecoration(
        color: isUser ? AppColors.primary : AppColors.card,
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(22),
          topRight: const Radius.circular(22),
          bottomLeft: Radius.circular(isUser ? 22 : 6),
          bottomRight: Radius.circular(isUser ? 6 : 22),
        ),
        boxShadow: isUser
            ? [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.25),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ]
            : AppColors.softShadow,
      ),
      child: isUser
          ? Text(
              text,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14.5,
                height: 1.45,
              ),
            )
          : richBotText(text),
    );
  }

  // ============================================================
  // RICH TEXT BOT (**tebal**, _sumber_, poin "• ")
  // ============================================================

  List<InlineSpan> boldSpans(String line) {
    final spans = <InlineSpan>[];
    int last = 0;

    for (final m in RegExp(r'\*\*(.+?)\*\*').allMatches(line)) {
      if (m.start > last) {
        spans.add(TextSpan(text: line.substring(last, m.start)));
      }

      spans.add(
        TextSpan(
          text: m.group(1),
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      );

      last = m.end;
    }

    if (last < line.length) {
      spans.add(TextSpan(text: line.substring(last)));
    }

    return spans;
  }

  Widget richBotText(String text) {
    const base = TextStyle(
      color: AppColors.textPrimary,
      fontSize: 14.5,
      height: 1.5,
    );

    final children = <Widget>[];

    for (final line in text.split('\n')) {
      final t = line.trimRight();

      if (t.isEmpty) {
        children.add(const SizedBox(height: 7));
        continue;
      }

      // Baris sumber: _Sumber: ..._
      if (t.length > 2 && t.startsWith('_') && t.endsWith('_')) {
        children.add(
          Text(
            t.substring(1, t.length - 1),
            style: const TextStyle(
              color: AppColors.textMuted,
              fontSize: 11.5,
              fontStyle: FontStyle.italic,
              height: 1.4,
            ),
          ),
        );
        continue;
      }

      // Poin daftar: "• ..." atau "- ..."
      final isBullet = t.startsWith('• ') || t.startsWith('- ');
      if (isBullet) {
        children.add(
          Padding(
            padding: const EdgeInsets.only(left: 4, top: 2),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 1),
                  child: Text('•', style: base),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text.rich(
                    TextSpan(style: base, children: boldSpans(t.substring(2))),
                  ),
                ),
              ],
            ),
          ),
        );
        continue;
      }

      children.add(
        Text.rich(
          TextSpan(style: base, children: boldSpans(t)),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: children,
    );
  }

  // ============================================================
  // TYPING INDICATOR
  // ============================================================

  Widget typingIndicator() {
    return Padding(
      padding: const EdgeInsets.only(left: 16, right: 16, bottom: 8),
      child: Row(
        children: [
          const RobotAvatar(size: 36),
          const SizedBox(width: 9),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(18),
              boxShadow: AppColors.softShadow,
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _TypingDot(delay: 0),
                SizedBox(width: 4),
                _TypingDot(delay: 150),
                SizedBox(width: 4),
                _TypingDot(delay: 300),
              ],
            ),
          ),
          const SizedBox(width: 9),
          const Text(
            "AI sedang mengetik...",
            style: TextStyle(color: AppColors.textMuted, fontSize: 11),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // HEADER
  // ============================================================

  Widget buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(6, 8, 6, 12),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
        boxShadow: AppColors.softShadow,
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(
              Icons.arrow_back_ios_new_rounded,
              color: AppColors.textPrimary,
              size: 21,
            ),
            onPressed: () => Navigator.pop(context),
          ),
          const RobotAvatar(size: 48),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "MindCare AI",
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 2),
                Row(
                  children: [
                    CircleAvatar(radius: 4, backgroundColor: AppColors.success),
                    SizedBox(width: 6),
                    Text(
                      "Online",
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_horiz_rounded,
                color: AppColors.textPrimary),
            color: AppColors.surfaceHigh,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            onSelected: (v) {
              if (v == 'new') _newConversation();
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'new', child: Text('Percakapan baru')),
            ],
          ),
        ],
      ),
    );
  }

  // ============================================================
  // PILIH LAYANAN (RINGKAS)
  // ============================================================

  Widget serviceSelector() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 6),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(22),
        boxShadow: AppColors.softShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.info_outline_rounded,
                    color: Colors.white, size: 15),
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Pilih layanan sesuai kebutuhanmu:',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          Row(
            children: [
              _servicePill(
                title: 'Informasi',
                icon: Icons.info_rounded,
                selected: selectedService == 'Informasi',
                onTap: () => selectService('Informasi'),
              ),
              const SizedBox(width: 8),
              _servicePill(
                title: 'Konsultasi',
                icon: Icons.favorite_rounded,
                selected: selectedService == 'Konsultasi',
                onTap: () => selectService('Konsultasi'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _servicePill({
    required String title,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        height: 38,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryDeep : AppColors.glass,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? AppColors.primaryDeep : AppColors.border,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon,
                size: 17,
                color: selected ? Colors.white : AppColors.primary),
            const SizedBox(width: 7),
            Text(
              title,
              style: TextStyle(
                color: selected ? Colors.white : AppColors.primaryLight,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // SUGGESTIONS
  // ============================================================

  Widget suggestionsWidget() {
    return SizedBox(
      height: 44,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: activeSuggestions.length,
        itemBuilder: (context, index) {
          return GestureDetector(
            onTap: isTyping ? null : () => sendMessage(activeSuggestions[index]),
            child: Container(
              margin: const EdgeInsets.only(right: 9),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: AppColors.border),
                boxShadow: AppColors.softShadow,
              ),
              child: Center(
                child: Text(
                  activeSuggestions[index],
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // ============================================================
  // INPUT AREA
  // ============================================================

  Widget inputArea() {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.92),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                enabled: !isTyping,
                minLines: 1,
                maxLines: 4,
                textCapitalization: TextCapitalization.sentences,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 14,
                ),
                onSubmitted: (_) {
                  if (!isTyping) sendMessage();
                },
                decoration: InputDecoration(
                  hintText: selectedService == 'Informasi'
                      ? "Tulis pertanyaanmu..."
                      : "Tulis pesanmu...",
                  hintStyle: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 14,
                  ),
                  filled: true,
                  fillColor: AppColors.glass,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 13,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(26),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(26),
                    borderSide: BorderSide.none,
                  ),
                  disabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(26),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(26),
                    borderSide: const BorderSide(
                      color: AppColors.primary,
                      width: 1.2,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            GestureDetector(
              onTap: isTyping ? null : () => sendMessage(),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isTyping ? AppColors.border : AppColors.primary,
                  boxShadow: isTyping
                      ? []
                      : [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.35),
                            blurRadius: 14,
                            offset: const Offset(0, 5),
                          ),
                        ],
                ),
                child: Center(
                  child: isTyping
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.primary,
                          ),
                        )
                      : const Icon(
                          Icons.send_rounded,
                          color: Colors.white,
                          size: 22,
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: AppBackground(
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              buildHeader(),
              serviceSelector(),
              Expanded(
                child: messages.isEmpty
                    ? _emptyChat()
                    : ListView.builder(
                        controller: scrollController,
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                        itemCount: messages.length,
                        itemBuilder: (context, index) {
                          final msg = messages[index];
                          final bool isUser = msg["sender"] == "user";

                          return Row(
                            mainAxisAlignment: isUser
                                ? MainAxisAlignment.end
                                : MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              if (!isUser) ...[
                                const RobotAvatar(size: 38),
                                const SizedBox(width: 8),
                              ],
                              Flexible(
                                child: bubble(msg["text"].toString(), isUser),
                              ),
                              if (isUser) ...[
                                const SizedBox(width: 8),
                                userAvatar(),
                              ],
                            ],
                          );
                        },
                      ),
              ),
              if (isTyping) typingIndicator(),
              if (!isTyping) suggestionsWidget(),
              const SizedBox(height: 8),
              inputArea(),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // EMPTY CHAT
  // ============================================================

  Widget _emptyChat() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 35),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const RobotImage(size: 120),
            const SizedBox(height: 14),
            Text(
              selectedService == 'Informasi'
                  ? "Informasi apa yang kamu butuhkan?"
                  : "Apa yang sedang kamu rasakan?",
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              selectedService == 'Informasi'
                  ? "Tanyakan hal seputar stres, kecemasan, emosi, dan kesehatan mental mahasiswa."
                  : "Ceritakan apa saja. Aku akan mendengarkan dan menemanimu.",
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12.5,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 14),
            const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.favorite_rounded,
                    color: AppColors.primaryLight, size: 14),
                SizedBox(width: 6),
                Flexible(
                  child: Text(
                    "Kamu tidak harus menghadapi semuanya sendiri",
                    style: TextStyle(color: AppColors.textMuted, fontSize: 11),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // DISPOSE
  // ============================================================

  @override
  void dispose() {
    controller.dispose();
    scrollController.dispose();
    TtsService.stop();
    super.dispose();
  }
}

// ==================================================================
// TYPING DOT
// ==================================================================

class _TypingDot extends StatefulWidget {
  final int delay;

  const _TypingDot({required this.delay});

  @override
  State<_TypingDot> createState() => _TypingDotState();
}

class _TypingDotState extends State<_TypingDot>
    with SingleTickerProviderStateMixin {
  late AnimationController animationController;

  @override
  void initState() {
    super.initState();

    animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    Future.delayed(Duration(milliseconds: widget.delay), () {
      if (mounted) animationController.repeat(reverse: true);
    });
  }

  @override
  void dispose() {
    animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween<double>(begin: 0.25, end: 1.0).animate(
        CurvedAnimation(
          parent: animationController,
          curve: Curves.easeInOut,
        ),
      ),
      child: Container(
        width: 6,
        height: 6,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.primary,
        ),
      ),
    );
  }
}
