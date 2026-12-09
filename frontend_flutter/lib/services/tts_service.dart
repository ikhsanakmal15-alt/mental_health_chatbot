import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// Hasil percobaan memutar suara.
enum TtsResult {
  ok, // suara diputar
  okFallbackLanguage, // diputar, tetapi bukan bahasa Indonesia
  failed, // mesin TTS tidak tersedia / gagal
}

/// Layanan suara (Text-to-Speech) satu instance untuk seluruh aplikasi.
///
/// Dibuat lebih tangguh daripada pemakaian langsung `FlutterTts`:
/// - inisialisasi sekali, menunggu mesin siap,
/// - memilih bahasa Indonesia bila tersedia, jika tidak memakai bahasa bawaan,
/// - membersihkan emoji dan format markdown sebelum dibaca,
/// - melaporkan hasil agar UI bisa memberi tahu pengguna bila suara gagal.
class TtsService {
  TtsService._();

  static final FlutterTts _tts = FlutterTts();
  static bool _ready = false;
  static bool _indonesianOk = false;

  /// Bernilai true saat suara sedang diputar (untuk indikator UI).
  static final ValueNotifier<bool> speaking = ValueNotifier<bool>(false);

  static bool get indonesianAvailable => _indonesianOk;

  /// Siapkan mesin TTS. Aman dipanggil berulang kali.
  static Future<void> init() async {
    if (_ready) return;

    try {
      await _tts.awaitSpeakCompletion(true);

      _tts.setStartHandler(() => speaking.value = true);
      _tts.setCompletionHandler(() => speaking.value = false);
      _tts.setCancelHandler(() => speaking.value = false);
      _tts.setErrorHandler((msg) {
        speaking.value = false;
        debugPrint('TTS error: $msg');
      });

      // Pilih bahasa Indonesia bila tersedia.
      for (final code in const ['id-ID', 'id_ID', 'in-ID']) {
        try {
          final available = await _tts.isLanguageAvailable(code);
          if (available == true || available == 1) {
            final r = await _tts.setLanguage(code);
            if (r == 1 || r == true) {
              _indonesianOk = true;
              break;
            }
          }
        } catch (e) {
          debugPrint('TTS cek bahasa $code gagal: $e');
        }
      }

      await _tts.setVolume(1.0);
      await _tts.setSpeechRate(0.48);
      await _tts.setPitch(1.0);

      _ready = true;
    } catch (e) {
      debugPrint('TTS init gagal: $e');
    }
  }

  /// Buang emoji, penanda markdown, dan batasi panjang agar nyaman didengar.
  static String clean(String raw, {int maxChars = 380}) {
    var t = raw
        .replaceAll(RegExp(r'\[\[OPSI:.*?\]\]', dotAll: true), '')
        .replaceAll('**', '')
        .replaceAll(RegExp(r'(?m)^_(.*)_$'), r'$1')
        .replaceAll(RegExp(r'(?m)^\s*[•\-]\s*'), '')
        // emoji & simbol pictograf
        .replaceAll(RegExp(r'[\u{1F000}-\u{1FFFF}]', unicode: true), '')
        .replaceAll(RegExp(r'[\u2600-\u27BF\uFE0F\u200D]'), '')
        .replaceAll(RegExp(r'\s*\n+\s*'), '. ')
        .replaceAll(RegExp(r'\.\s*\.'), '.')
        .replaceAll(RegExp(r'\s{2,}'), ' ')
        .trim();

    if (t.length > maxChars) {
      final cut = t.substring(0, maxChars);
      final lastStop = cut.lastIndexOf(RegExp(r'[.!?]'));
      t = lastStop > maxChars ~/ 2 ? cut.substring(0, lastStop + 1) : cut;
    }
    return t;
  }

  /// Putar teks. Mengembalikan hasil agar UI dapat memberi tahu pengguna.
  static Future<TtsResult> speak(String raw) async {
    final text = clean(raw);
    if (text.isEmpty) return TtsResult.ok;

    try {
      await init();
      await _tts.stop();
      final r = await _tts.speak(text);
      final ok = r == 1 || r == true;
      if (!ok) return TtsResult.failed;
      return _indonesianOk ? TtsResult.ok : TtsResult.okFallbackLanguage;
    } catch (e) {
      debugPrint('TTS speak gagal: $e');
      speaking.value = false;
      return TtsResult.failed;
    }
  }

  static Future<void> stop() async {
    try {
      await _tts.stop();
    } catch (_) {}
    speaking.value = false;
  }
}
