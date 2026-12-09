import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../core/constants/app_style.dart';
import '../models/content_item.dart';
import '../screens/content/content_detail_screen.dart';
import 'app_widgets.dart';

void openContent(BuildContext context, ContentItem item) {
  Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => ContentDetailScreen(item: item)),
  );
}

String contentMeta(ContentItem item) =>
    '${item.minutes} menit • ${item.category}';

/// Gambar sampul konten. Bila file gambar tidak ada, tampil gradien + ikon.
class ContentImage extends StatelessWidget {
  final ContentItem item;
  final double? width;
  final double? height;

  const ContentImage({super.key, required this.item, this.width, this.height});

  @override
  Widget build(BuildContext context) {
    final style = item.style;

    return Image.asset(
      item.image,
      width: width,
      height: height,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [style.color.withValues(alpha: 0.5), AppColors.surfaceTint],
          ),
        ),
        child: Icon(style.icon, color: style.color, size: 36),
      ),
    );
  }
}

/// Baris konten dengan gambar (daftar Tips/Artikel dan "Bacaan lain").
class ContentTile extends StatelessWidget {
  final ContentItem item;

  const ContentTile({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final style = item.style;

    return AppCard(
      onTap: () => openContent(context, item),
      padding: const EdgeInsets.all(10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: SizedBox(
              width: 96,
              height: 96,
              child: ContentImage(item: item, width: 96, height: 96),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TagPill(label: item.category, color: style.color),
                const SizedBox(height: 7),
                Text(
                  item.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.title.copyWith(fontSize: 15),
                ),
                const SizedBox(height: 4),
                Text(
                  item.summary,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.body.copyWith(fontSize: 12.5, height: 1.4),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(Icons.schedule_rounded,
                        size: 13, color: AppColors.textMuted),
                    const SizedBox(width: 4),
                    Text('${item.minutes} menit', style: AppText.caption),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Kartu besar dengan gambar penuh + gradasi gelap di bawah teks.
class ContentHeroCard extends StatelessWidget {
  final ContentItem item;
  final String eyebrow;

  const ContentHeroCard({super.key, required this.item, required this.eyebrow});

  @override
  Widget build(BuildContext context) {
    final style = item.style;

    return GestureDetector(
      onTap: () => openContent(context, item),
      child: Container(
        height: 210,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.hero),
          border: Border.all(color: style.color.withValues(alpha: 0.35)),
          boxShadow: [
            BoxShadow(
              color: style.color.withValues(alpha: 0.25),
              blurRadius: 22,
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
              // gradasi supaya teks terbaca
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0x14000000), Color(0xE60A0B1A)],
                    stops: [0.15, 1.0],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.92),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        eyebrow.toUpperCase(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      item.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.h1.copyWith(fontSize: 21),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        TagPill(label: item.category, color: style.color),
                        const SizedBox(width: 8),
                        Text('${item.minutes} menit',
                            style: AppText.caption
                                .copyWith(color: Colors.white70)),
                        const Spacer(),
                        Container(
                          width: 32,
                          height: 32,
                          decoration: const BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.arrow_forward_rounded,
                              size: 18, color: Colors.white),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Kartu mini bergambar untuk carousel horizontal di Home.
class ContentMiniCard extends StatelessWidget {
  final ContentItem item;

  const ContentMiniCard({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 200,
      child: GestureDetector(
        onTap: () => openContent(context, item),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColors.border),
            boxShadow: AppColors.softShadow,
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 92,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ContentImage(item: item),
                    Positioned(
                      left: 10,
                      top: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.45),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          item.kind == ContentKind.tip ? 'TIPS' : 'ARTIKEL',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          item.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.title.copyWith(fontSize: 13.5),
                        ),
                      ),
                      Text(
                        contentMeta(item),
                        style: AppText.caption,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
