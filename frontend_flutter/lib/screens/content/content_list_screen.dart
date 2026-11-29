import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_style.dart';
import '../../models/content_item.dart';
import '../../services/content_repository.dart';
import '../../widgets/app_widgets.dart';
import '../../widgets/content_widgets.dart';

/// Layar daftar bersama untuk Tips dan Artikel (satu desain, dua konten).
///
/// Setiap layar dibuka atau ditarik ke bawah (refresh), urutan konten
/// diacak dan kartu utama diperbarui.
class ContentListScreen extends StatefulWidget {
  final ContentKind kind;
  final String? initialCategory;

  const ContentListScreen({
    super.key,
    required this.kind,
    this.initialCategory,
  });

  @override
  State<ContentListScreen> createState() => _ContentListScreenState();
}

class _ContentListScreenState extends State<ContentListScreen> {
  static const String all = 'Semua';

  late List<ContentItem> items;
  late ContentItem hero;
  String selected = all;
  int round = 0;

  bool get isTip => widget.kind == ContentKind.tip;

  @override
  void initState() {
    super.initState();
    _shuffle();

    final initial = widget.initialCategory;
    if (initial != null && items.any((e) => e.category == initial)) {
      selected = initial;
    }

    // Ambil konten terbaru dari server (bila ada), lalu segarkan tampilan.
    ContentRepository.refreshRemote(widget.kind).then((changed) {
      if (changed && mounted) setState(_shuffle);
    });
  }

  void _shuffle() {
    items = ContentRepository.shuffled(widget.kind);
    hero = isTip
        ? ContentRepository.forNow(widget.kind)
        : ContentRepository.dailyPick(widget.kind);
    round++;
  }

  Future<void> _onRefresh() async {
    await ContentRepository.refreshRemote(widget.kind);
    if (mounted) setState(_shuffle);
  }

  List<String> get categories {
    final set = <String>{};
    for (final e in items) {
      set.add(e.category);
    }
    final list = set.toList()..sort();
    return [all, ...list];
  }

  List<ContentItem> get visible {
    if (selected == all) {
      return items.where((e) => e.id != hero.id).toList();
    }
    return items.where((e) => e.category == selected).toList();
  }

  @override
  Widget build(BuildContext context) {
    final list = visible;
    final canPop = Navigator.of(context).canPop();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: AppBackground(
        child: SafeArea(
          bottom: false,
          child: RefreshIndicator(
            color: AppColors.primaryLight,
            backgroundColor: AppColors.surface,
            onRefresh: _onRefresh,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                // ---------------- HEADER ----------------
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                        AppSpace.page, 12, AppSpace.page, 0),
                    child: Row(
                      children: [
                        if (canPop) ...[
                          IconButton(
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                            onPressed: () => Navigator.pop(context),
                            icon: const Icon(Icons.arrow_back_rounded),
                          ),
                          const SizedBox(width: 12),
                        ],
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(isTip ? 'Tips Harian' : 'Artikel',
                                  style: AppText.h1),
                              const SizedBox(height: 2),
                              Text(
                                isTip
                                    ? 'Langkah kecil untuk dirimu hari ini'
                                    : 'Bacaan singkat yang bisa dipercaya',
                                style: AppText.caption,
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Acak ulang',
                          onPressed: () => setState(_shuffle),
                          icon: const Icon(
                            Icons.shuffle_rounded,
                            color: AppColors.primaryLight,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // ---------------- HERO ----------------
                if (selected == all)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                          AppSpace.page, 20, AppSpace.page, 0),
                      child: FadeSlideIn(
                        key: ValueKey('hero-$round'),
                        child: ContentHeroCard(
                          item: hero,
                          eyebrow: isTip
                              ? 'Cocok untuk ${ContentRepository.partOfDayLabel()}'
                              : 'Pilihan hari ini',
                        ),
                      ),
                    ),
                  ),

                // ---------------- FILTER ----------------
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 20),
                    child: SizedBox(
                      height: 40,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        padding:
                            const EdgeInsets.symmetric(horizontal: AppSpace.page),
                        itemCount: categories.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 8),
                        itemBuilder: (_, i) {
                          final c = categories[i];
                          return FilterPill(
                            label: c,
                            selected: c == selected,
                            onTap: () => setState(() => selected = c),
                          );
                        },
                      ),
                    ),
                  ),
                ),

                // ---------------- LIST ----------------
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(
                      AppSpace.page, 16, AppSpace.page, 0),
                  sliver: SliverList.separated(
                    itemCount: list.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (_, i) => FadeSlideIn(
                      key: ValueKey('${list[i].id}-$round-$selected'),
                      index: i,
                      child: ContentTile(item: list[i]),
                    ),
                  ),
                ),

                // ---------------- FOOTER ----------------
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                        AppSpace.page + 4, 24, AppSpace.page + 4, 120),
                    child: Text(
                      'Informasi bersifat edukatif dan bukan pengganti bantuan profesional. '
                      'Tarik ke bawah untuk memuat konten lain.',
                      textAlign: TextAlign.center,
                      style: AppText.caption,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
