import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_style.dart';
import '../../models/content_item.dart';
import '../../services/content_repository.dart';
import '../../widgets/app_widgets.dart';
import '../../widgets/content_widgets.dart';
import '../chat/chat_screen.dart';

/// Detail bersama untuk Tips dan Artikel.
class ContentDetailScreen extends StatefulWidget {
  final ContentItem item;

  const ContentDetailScreen({super.key, required this.item});

  @override
  State<ContentDetailScreen> createState() => _ContentDetailScreenState();
}

class _ContentDetailScreenState extends State<ContentDetailScreen> {
  late final List<ContentItem> related;

  @override
  void initState() {
    super.initState();
    related = ContentRepository.related(widget.item, 3);
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final style = item.style;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: AppBackground(
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              pinned: true,
              backgroundColor: AppColors.background.withValues(alpha: 0.85),
              surfaceTintColor: Colors.transparent,
              title: Text(
                item.kind == ContentKind.tip ? 'Tips' : 'Artikel',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),

            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                    AppSpace.page, 8, AppSpace.page, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ---------------- COVER ----------------
                    Container(
                      height: 200,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(AppRadius.hero),
                        border: Border.all(
                          color: style.color.withValues(alpha: 0.35),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: style.color.withValues(alpha: 0.25),
                            blurRadius: 24,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(AppRadius.hero),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            ContentImage(item: item),
                            const DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Color(0x00000000),
                                    Color(0x990A0B1A),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    Row(
                      children: [
                        TagPill(label: item.category, color: style.color),
                        const SizedBox(width: 8),
                        Text('${item.minutes} menit baca',
                            style: AppText.caption),
                      ],
                    ),

                    const SizedBox(height: 12),
                    Text(item.title, style: AppText.h1),
                    const SizedBox(height: 10),
                    Text(item.summary, style: AppText.body),

                    const SizedBox(height: 8),
                    const Divider(color: AppColors.divider, height: 32),

                    // ---------------- ISI ----------------
                    for (final s in item.sections) _Section(section: s),

                    // ---------------- COBA SEKARANG ----------------
                    if (item.tryNow != null) ...[
                      const SizedBox(height: 4),
                      AppCard(
                        color: style.color.withValues(alpha: 0.10),
                        borderColor: style.color.withValues(alpha: 0.30),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.bolt_rounded,
                                color: style.color, size: 22),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Coba sekarang',
                                      style: AppText.title
                                          .copyWith(color: style.color)),
                                  const SizedBox(height: 4),
                                  Text(item.tryNow!, style: AppText.body),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],

                    const SizedBox(height: 18),

                    if (item.source.isNotEmpty)
                      Text('Sumber: ${item.source}', style: AppText.caption),
                    const SizedBox(height: 4),
                    const Text(
                      'Informasi bersifat edukatif dan bukan pengganti bantuan profesional.',
                      style: AppText.caption,
                    ),

                    const SizedBox(height: 24),

                    // ---------------- CTA CHAT ----------------
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton.icon(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const ChatScreen()),
                        ),
                        icon: const Icon(Icons.chat_bubble_rounded, size: 18),
                        label: const Text(
                          'Bicarakan dengan MindCare AI',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),

                    // ---------------- TERKAIT ----------------
                    if (related.isNotEmpty) ...[
                      const SizedBox(height: 32),
                      const SectionHeader(title: 'Bacaan lain untuk kamu'),
                      const SizedBox(height: 12),
                      for (final r in related) ...[
                        ContentTile(item: r),
                        const SizedBox(height: 12),
                      ],
                    ],

                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final ContentSection section;

  const _Section({required this.section});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (section.heading.isNotEmpty) ...[
            Text(section.heading, style: AppText.title),
            const SizedBox(height: 8),
          ],
          if (section.text.isNotEmpty)
            Text(section.text, style: AppText.body),
          for (final b in section.bullets)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 8, right: 12),
                    child: Container(
                      width: 5,
                      height: 5,
                      decoration: const BoxDecoration(
                        color: AppColors.primaryLight,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  Expanded(child: Text(b, style: AppText.body)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
