import 'dart:convert';
import 'dart:math';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/content_item.dart';
import 'content_pool.dart';

/// Sumber konten untuk Tips & Artikel.
///
/// "Real time" di sini berarti:
///  1. Urutan konten diacak setiap layar dibuka / ditarik untuk refresh.
///  2. "Pilihan hari ini" berganti otomatis tiap hari.
///  3. "Cocok untuk sekarang" mengikuti waktu (pagi / siang / malam).
///  4. Bila server menyediakan konten (GET /tips/ dan /articles/), konten
///     server digabung dan langsung tampil tanpa perlu memperbarui aplikasi.
class ContentRepository {
  ContentRepository._();

  static final Map<ContentKind, List<ContentItem>> _remoteCache = {};

  // ---------------------------------------------------------
  // Waktu
  // ---------------------------------------------------------

  /// 'pagi' | 'siang' | 'malam'
  static String partOfDay([DateTime? now]) {
    final h = (now ?? DateTime.now()).hour;
    if (h >= 4 && h < 11) return 'pagi';
    if (h >= 11 && h < 18) return 'siang';
    return 'malam';
  }

  static String greeting([DateTime? now]) {
    final h = (now ?? DateTime.now()).hour;
    if (h >= 4 && h < 11) return 'Selamat pagi';
    if (h >= 11 && h < 15) return 'Selamat siang';
    if (h >= 15 && h < 18) return 'Selamat sore';
    return 'Selamat malam';
  }

  static String partOfDayLabel([DateTime? now]) {
    switch (partOfDay(now)) {
      case 'pagi':
        return 'pagi ini';
      case 'siang':
        return 'siang ini';
      default:
        return 'malam ini';
    }
  }

  // ---------------------------------------------------------
  // Data
  // ---------------------------------------------------------

  static List<ContentItem> _local(ContentKind kind) =>
      kind == ContentKind.tip ? ContentPool.tips : ContentPool.articles;

  /// Konten lokal + hasil server (bila sudah pernah diambil), diacak.
  static List<ContentItem> shuffled(ContentKind kind) {
    final all = <ContentItem>[
      ...(_remoteCache[kind] ?? const []),
      ..._local(kind),
    ];
    all.shuffle(Random(DateTime.now().microsecondsSinceEpoch));
    return all;
  }

  /// Mengambil konten dari server. Gagal / kosong = aman (pakai lokal).
  /// Mengembalikan true bila ada konten server baru.
  static Future<bool> refreshRemote(ContentKind kind) async {
    try {
      final path = kind == ContentKind.tip ? 'tips' : 'articles';

      final response = await http
          .get(Uri.parse('${ApiConfig.baseUrl}/$path/'))
          .timeout(const Duration(seconds: 4));

      if (response.statusCode != 200) return false;

      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is! List || decoded.isEmpty) return false;

      final items = decoded
          .whereType<Map<String, dynamic>>()
          .map((e) => ContentItem.fromJson(e, kind))
          .where((e) => e.title.isNotEmpty)
          .toList();

      if (items.isEmpty) return false;

      _remoteCache[kind] = items;
      return true;
    } catch (_) {
      return false;
    }
  }

  // ---------------------------------------------------------
  // Pilihan otomatis
  // ---------------------------------------------------------

  /// Satu konten yang stabil sepanjang hari, berganti besok.
  static ContentItem dailyPick(ContentKind kind, [DateTime? now]) {
    final d = now ?? DateTime.now();
    final day = DateTime(d.year, d.month, d.day)
        .difference(DateTime(2024))
        .inDays;
    final list = [..._local(kind), ...(_remoteCache[kind] ?? const [])];
    final salt = kind == ContentKind.tip ? 3 : 7;
    return list[(day * salt + salt) % list.length];
  }

  /// Konten yang cocok dengan waktu sekarang (acak di antara yang cocok).
  static ContentItem forNow(ContentKind kind, [DateTime? now]) {
    final part = partOfDay(now);
    final list = [..._local(kind), ...(_remoteCache[kind] ?? const [])];
    final match = list
        .where((e) => e.time == part || e.time == 'kapan saja')
        .toList();
    final pool = match.isEmpty ? list : match;
    return pool[Random().nextInt(pool.length)];
  }

  /// Campuran tips + artikel untuk bagian "Untuk kamu" di Home.
  static List<ContentItem> mixForYou(int count, {String? excludeId}) {
    final tips = shuffled(ContentKind.tip);
    final arts = shuffled(ContentKind.article);
    final mixed = <ContentItem>[];

    for (var i = 0; i < max(tips.length, arts.length); i++) {
      if (i < tips.length) mixed.add(tips[i]);
      if (i < arts.length) mixed.add(arts[i]);
    }

    return mixed.where((e) => e.id != excludeId).take(count).toList();
  }

  /// Bacaan terkait (kategori sama dahulu, lalu acak).
  static List<ContentItem> related(ContentItem item, int count) {
    final all = [
      ...shuffled(ContentKind.tip),
      ...shuffled(ContentKind.article),
    ].where((e) => e.id != item.id).toList();

    all.sort((a, b) {
      final sa = a.category == item.category ? 0 : 1;
      final sb = b.category == item.category ? 0 : 1;
      return sa.compareTo(sb);
    });

    return all.take(count).toList();
  }
}
