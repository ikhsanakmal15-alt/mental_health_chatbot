import 'dart:math';

import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_style.dart';
import '../../models/content_item.dart';
import '../../services/content_repository.dart';
import '../../widgets/app_widgets.dart';
import '../../widgets/content_widgets.dart';
import '../article/article_screen.dart';
import '../chat/chat_screen.dart';
import '../counselor/counselor_screen.dart';
import '../history/history_screen.dart';
import '../profile/profile_screen.dart';
import '../tips/tips_screen.dart';

class HomeScreen extends StatefulWidget {
  final String userName;
  final String userEmail;

  const HomeScreen({
    super.key,
    required this.userName,
    required this.userEmail,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _Mood {
  final String emoji;
  final String label;
  final String category; // kategori tips yang disarankan
  final List<String> messages;

  const _Mood(this.emoji, this.label, this.category, this.messages);
}

class _HomeScreenState extends State<HomeScreen> {
  static const List<_Mood> moods = [
    _Mood('😄', 'Senang', 'Refleksi', [
      'Senang mendengarnya. Coba catat apa yang membuat harimu baik.',
      'Nikmati momen ini, dan simpan satu hal yang kamu syukuri.',
    ]),
    _Mood('🙂', 'Biasa', 'Fokus', [
      'Hari yang biasa pun berharga. Satu langkah kecil sudah cukup.',
      'Tidak apa-apa merasa biasa saja. Pelan-pelan juga maju.',
    ]),
    _Mood('😴', 'Lelah', 'Tidur', [
      'Tubuh dan pikiranmu mungkin butuh jeda. Istirahat bukan tanda malas.',
      'Terima kasih sudah bertahan. Beri dirimu waktu untuk pulih.',
    ]),
    _Mood('😟', 'Cemas', 'Napas', [
      'Terima kasih sudah jujur. Coba tarik napas pelan dulu, kita lakukan perlahan.',
      'Rasa cemas itu bisa dikelola. Mulai dari satu napas yang tenang.',
    ]),
    _Mood('😢', 'Sedih', 'Sosial', [
      'Perasaan ini valid. Kamu tidak harus melewatinya sendirian.',
      'Kalau terasa berat, ceritakan saja. Aku di sini untuk mendengarkan.',
    ]),
  ];

  late ContentItem hero;
  late List<ContentItem> forYou;

  int? selectedMood;
  String moodMessage = '';

  @override
  void initState() {
    super.initState();
    _load();

    // Sinkronkan konten dari server (bila ada) lalu segarkan.
    Future.wait([
      ContentRepository.refreshRemote(ContentKind.tip),
      ContentRepository.refreshRemote(ContentKind.article),
    ]).then((r) {
      if (mounted && r.any((e) => e)) setState(_load);
    });
  }

  void _load() {
    hero = ContentRepository.dailyPick(ContentKind.tip);
    forYou = ContentRepository.mixForYou(6, excludeId: hero.id);
  }

  void _push(Widget page) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => page));

  void _openProfile() => _push(
        ProfileScreen(
          userName: widget.userName,
          userEmail: widget.userEmail,
        ),
      );

  void _selectMood(int i) {
    final msgs = moods[i].messages;
    setState(() {
      selectedMood = i;
      moodMessage = msgs[Random().nextInt(msgs.length)];
    });
  }

  @override
  Widget build(BuildContext context) {
    final name = widget.userName.trim().isEmpty
        ? 'Mahasiswa'
        : widget.userName.trim();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: AppBackground(
        child: SafeArea(
          bottom: false,
          child: RefreshIndicator(
            color: AppColors.primaryLight,
            backgroundColor: AppColors.surface,
            onRefresh: () async {
              await Future.wait([
                ContentRepository.refreshRemote(ContentKind.tip),
                ContentRepository.refreshRemote(ContentKind.article),
              ]);
              if (mounted) setState(_load);
            },
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(
                  AppSpace.page, 12, AppSpace.page, 120),
              children: [
                _header(name),
                const SizedBox(height: 22),

                // ---------------- TIP HARI INI ----------------
                FadeSlideIn(
                  child: ContentHeroCard(
                    item: hero,
                    eyebrow: 'Tips hari ini',
                  ),
                ),

                const SizedBox(height: 28),
                _moodSection(),

                const SizedBox(height: 28),
                _quickAccess(),

                const SizedBox(height: 28),
                SectionHeader(
                  title: 'Untuk kamu',
                  subtitle: 'Berganti setiap kamu datang',
                  trailing: TextButton(
                    onPressed: () => _push(const ArticleScreen()),
                    child: const Text(
                      'Lihat artikel',
                      style: TextStyle(color: AppColors.primaryLight),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 168,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    clipBehavior: Clip.none,
                    itemCount: forYou.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 12),
                    itemBuilder: (_, i) => ContentMiniCard(item: forYou[i]),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ===========================================================
  // HEADER
  // ===========================================================
  Widget _header(String name) {
    final initial = name.isNotEmpty ? name[0].toUpperCase() : 'M';

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${ContentRepository.greeting()},',
                style: AppText.body,
              ),
              const SizedBox(height: 2),
              Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.h1,
              ),
            ],
          ),
        ),
        GestureDetector(
          onTap: _openProfile,
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.circular(16),
            ),
            alignment: Alignment.center,
            child: Text(
              initial,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ===========================================================
  // MOOD
  // ===========================================================
  Widget _moodSection() {
    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Bagaimana perasaanmu?', style: AppText.title),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (var i = 0; i < moods.length; i++) _moodButton(i),
            ],
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOut,
            alignment: Alignment.topCenter,
            child: selectedMood == null
                ? const SizedBox(width: double.infinity)
                : Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(moodMessage, style: AppText.body),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          children: [
                            ActionChip(
                              backgroundColor:
                                  AppColors.primary.withValues(alpha: 0.18),
                              side: BorderSide.none,
                              label: const Text('Lihat tips yang cocok'),
                              onPressed: () => _push(
                                TipsScreen(
                                  initialCategory:
                                      moods[selectedMood!].category,
                                ),
                              ),
                            ),
                            ActionChip(
                              backgroundColor: AppColors.glass,
                              side: BorderSide.none,
                              label: const Text('Bercerita ke AI'),
                              onPressed: () => _push(const ChatScreen()),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _moodButton(int i) {
    final m = moods[i];
    final active = selectedMood == i;

    return GestureDetector(
      onTap: () => _selectMood(i),
      child: Column(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: active
                  ? AppColors.primary.withValues(alpha: 0.25)
                  : AppColors.glass,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: active
                    ? AppColors.primary.withValues(alpha: 0.7)
                    : Colors.transparent,
              ),
            ),
            alignment: Alignment.center,
            child: Text(m.emoji, style: const TextStyle(fontSize: 24)),
          ),
          const SizedBox(height: 6),
          Text(
            m.label,
            style: AppText.caption.copyWith(
              color: active ? Colors.white : AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }

  // ===========================================================
  // AKSES CEPAT
  // ===========================================================
  Widget _quickAccess() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _quick('Chat AI', Icons.chat_bubble_rounded, AppColors.primaryLight,
            () => _push(const ChatScreen())),
        _quick('Tips', Icons.lightbulb_rounded, AppColors.accentAmber,
            () => _push(const TipsScreen())),
        _quick('Riwayat', Icons.history_rounded, AppColors.accentTeal,
            () => _push(const HistoryScreen())),
        _quick('Konselor', Icons.people_alt_rounded, AppColors.accentGreen,
            () => _push(const CounselorScreen())),
      ],
    );
  }

  Widget _quick(
    String label,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 76,
        child: Column(
          children: [
            IconTile(icon: icon, color: color, size: 58),
            const SizedBox(height: 8),
            Text(
              label,
              style: AppText.caption.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
