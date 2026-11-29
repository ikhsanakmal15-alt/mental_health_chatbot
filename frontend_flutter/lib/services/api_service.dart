import 'dart:convert';
import 'package:http/http.dart' as http;

import '../config/api_config.dart';

/// Hasil balasan chatbot: teks bersih + daftar tombol saran.
///
/// Rasa mengirim penanda  [[OPSI: a | b | c]]  di akhir teks. Penanda itu
/// dibuang dari teks dan diubah menjadi tombol saran di layar chat.
class BotReply {
  final String text;
  final List<String> options;

  const BotReply(this.text, this.options);

  static final RegExp _tag = RegExp(r'\[\[OPSI:(.*?)\]\]', dotAll: true);

  factory BotReply.parse(String raw) {
    final match = _tag.firstMatch(raw);

    if (match == null) {
      return BotReply(raw.trim(), const []);
    }

    final options = match
        .group(1)!
        .split('|')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    return BotReply(raw.replaceAll(_tag, '').trim(), options);
  }

  /// Teks tanpa format markdown ringan (untuk TTS / ringkasan riwayat).
  String get plain => text
      .replaceAll('**', '')
      .replaceAll(RegExp(r'(?m)^_(.*)_$'), r'$1')
      .replaceAll('•', '')
      .replaceAll('💡', '')
      .trim();
}

class ApiService {
  static const String baseUrl = ApiConfig.baseUrl;

  static Future<String> sendMessage(
    String message,
  ) async {
    final response = await http.post(
      Uri.parse(
        "$baseUrl/chat",
      ),
      headers: {
        "Content-Type": "application/json",
      },
      body: jsonEncode({
        "user_id": ApiConfig.testUserId,
        "message": message,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      return data["reply"];
    }

    throw Exception(
      "Gagal terhubung ke server",
    );
  }

  /// Versi yang memisahkan teks dan tombol saran dari balasan chatbot.
  static Future<BotReply> sendMessageRich(String message) async {
    final raw = await sendMessage(message);
    return BotReply.parse(raw);
  }

  static Future<List<dynamic>> getHistory() async {
    final response = await http.get(
      Uri.parse(
        "$baseUrl/history/${ApiConfig.testUserId}",
      ),
    );

    if (response.statusCode == 200) {
      return jsonDecode(
        response.body,
      );
    }

    return [];
  }
}
