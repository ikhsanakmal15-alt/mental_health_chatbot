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

/// Baris konten ringkas (dipakai di daftar Tips/Artikel dan "Bacaan lain").
class ContentTile extends StatelessWidget {
  final ContentItem item;

  const ContentTile({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final style = item.style;

    return AppCard(
      onTap: () => openContent(context, item),
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconTile(icon: style.icon, color: style.color),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.title,
                ),
                const SizedBox(height: 4),
                Text(
                  item.summary,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.body.copyWith(fontSize: 13, height: 1.45),
                ),
                const SizedBox(height: 8),
                Text(contentMeta(item), style: AppText.caption),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Kartu besar berlatar gradien kategori (tanpa gambar).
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
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.hero),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              style.color.withValues(alpha: 0.32),
              AppColors.surfaceTint,
            ],
          ),
          border: Border.all(color: style.color.withValues(alpha: 0.25)),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.hero),
          child: Stack(
            children: [
              Positioned(
                right: -18,
                bottom: -22,
                child: Icon(
                  style.icon,
                  size: 130,
                  color: style.color.withValues(alpha: 0.14),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(eyebrow.toUpperCase(), style: AppText.eyebrow),
                    const SizedBox(height: 10),
                    Text(
                      item.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.h1.copyWith(fontSize: 21),
                    ),
                    const SizedBox(height: 8),
                    Padding(
                      padding: const EdgeInsets.only(right: 56),
                      child: Text(
                        item.summary,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.body,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        TagPill(label: item.category, color: style.color),
                        const SizedBox(width: 8),
                        Text('${item.minutes} menit', style: AppText.caption),
                        const Spacer(),
                        const Icon(
                          Icons.arrow_forward_rounded,
                          size: 20,
                          color: Colors.white70,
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

/// Kartu mini untuk carousel horizontal di Home.
class ContentMiniCard extends StatelessWidget {
  final ContentItem item;

  const ContentMiniCard({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final style = item.style;

    return SizedBox(
      width: 220,
      child: AppCard(
        onTap: () => openContent(context, item),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                IconTile(icon: style.icon, color: style.color, size: 38),
                const Spacer(),
                Text(
                  item.kind == ContentKind.tip ? 'TIPS' : 'ARTIKEL',
                  style: AppText.caption.copyWith(letterSpacing: 0.8),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Expanded(
              child: Text(
                item.title,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: AppText.title,
              ),
            ),
            const SizedBox(height: 8),
            Text(contentMeta(item), style: AppText.caption),
          ],
        ),
      ),
    );
  }
}
