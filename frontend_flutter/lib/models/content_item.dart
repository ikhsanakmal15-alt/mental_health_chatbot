import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';

enum ContentKind { tip, article }

class ContentSection {
  final String heading;
  final String text;
  final List<String> bullets;

  const ContentSection({
    this.heading = '',
    this.text = '',
    this.bullets = const [],
  });
}

/// Gaya visual per kategori (ikon + warna) agar kartu konsisten
/// tanpa memerlukan file gambar.
class CategoryStyle {
  final IconData icon;
  final Color color;

  const CategoryStyle(this.icon, this.color);

  /// Gambar per kategori (dari assets/images). Beberapa kategori punya
  /// lebih dari satu gambar; dipilih stabil berdasarkan id konten.
  static String imageFor(String category, String id) {
    const base = 'assets/images/';
    List<String> pics;
    switch (category.toLowerCase()) {
      case 'tidur':
        pics = ['sleep.jpg'];
        break;
      case 'napas':
        pics = ['napas.jpg'];
        break;
      case 'anxiety':
        pics = ['anxiety.jpg'];
        break;
      case 'gerak':
      case 'nutrisi':
        pics = ['exercise.jpg'];
        break;
      case 'fokus':
        pics = ['productivity.jpg', 'study.jpg'];
        break;
      case 'produktivitas':
        pics = ['productivity.jpg'];
        break;
      case 'burnout':
        pics = ['burnout.jpg'];
        break;
      case 'skripsi':
        pics = ['study.jpg'];
        break;
      case 'emosi':
        pics = ['stress.jpg', 'overthinking.jpg'];
        break;
      case 'mindset':
        pics = ['overthinking.jpg', 'mindset.jpg'];
        break;
      case 'digital':
        pics = ['overthinking.jpg', 'productivity.jpg'];
        break;
      case 'sosial':
      case 'relasi':
      case 'bantuan':
        pics = ['stress.jpg', 'bantuan.jpg'];
        break;
      default: // Refleksi, dll.
        pics = ['refleksi.jpg', 'overthinking.jpg'];
    }
    final h = id.codeUnits.fold<int>(0, (a, b) => (a * 31 + b) & 0x7fffffff);
    return base + pics[h % pics.length];
  }

  static CategoryStyle of(String category) {
    switch (category.toLowerCase()) {
      case 'tidur':
        return const CategoryStyle(Icons.bedtime_rounded, AppColors.primaryLight);
      case 'napas':
      case 'anxiety':
        return const CategoryStyle(Icons.air_rounded, AppColors.accentTeal);
      case 'gerak':
        return const CategoryStyle(
            Icons.directions_walk_rounded, AppColors.accentGreen);
      case 'fokus':
      case 'produktivitas':
        return const CategoryStyle(
            Icons.center_focus_strong_rounded, AppColors.accentAmber);
      case 'sosial':
      case 'relasi':
        return const CategoryStyle(Icons.forum_rounded, AppColors.accentRose);
      case 'digital':
        return const CategoryStyle(
            Icons.phone_android_rounded, AppColors.accentBlue);
      case 'nutrisi':
        return const CategoryStyle(
            Icons.local_drink_rounded, AppColors.accentBlue);
      case 'burnout':
        return const CategoryStyle(
            Icons.battery_alert_rounded, AppColors.accentAmber);
      case 'skripsi':
        return const CategoryStyle(Icons.school_rounded, AppColors.primaryLight);
      case 'bantuan':
        return const CategoryStyle(
            Icons.volunteer_activism_rounded, AppColors.accentRose);
      default: // Refleksi, Mindset, Emosi, dll.
        return const CategoryStyle(
            Icons.spa_rounded, AppColors.primaryLight);
    }
  }
}

class ContentItem {
  final String id;
  final ContentKind kind;
  final String title;
  final String category;
  final String summary;
  final List<ContentSection> sections;
  final String? tryNow;
  final String source;
  final int minutes;

  /// 'pagi' | 'siang' | 'malam' | 'kapan saja'
  final String time;

  const ContentItem({
    required this.id,
    required this.kind,
    required this.title,
    required this.category,
    required this.summary,
    required this.sections,
    this.tryNow,
    this.source = '',
    this.minutes = 3,
    this.time = 'kapan saja',
  });

  CategoryStyle get style => CategoryStyle.of(category);

  /// Path gambar sampul untuk kartu & detail.
  String get image => CategoryStyle.imageFor(category, id);

  /// Dari JSON server (endpoint /tips/ dan /articles/).
  /// Field yang dipakai: id, title, content, category?, summary?,
  /// source?, minutes?
  factory ContentItem.fromJson(Map<String, dynamic> json, ContentKind kind) {
    final content = (json['content'] ?? '').toString().trim();
    final paragraphs = content
        .split(RegExp(r'\n\s*\n'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    final summary = (json['summary'] ?? '').toString().trim().isNotEmpty
        ? json['summary'].toString().trim()
        : (paragraphs.isNotEmpty ? paragraphs.first : '');

    return ContentItem(
      id: 'remote-${kind.name}-${json['id'] ?? json['title']}',
      kind: kind,
      title: (json['title'] ?? '').toString(),
      category: (json['category'] ??
              (kind == ContentKind.tip ? 'Refleksi' : 'Mindset'))
          .toString(),
      summary: summary,
      sections: [
        for (final p in paragraphs) ContentSection(text: p),
      ],
      source: (json['source'] ?? '').toString(),
      minutes: int.tryParse('${json['minutes'] ?? ''}') ??
          (content.length / 900).ceil().clamp(1, 10).toInt(),
    );
  }
}
