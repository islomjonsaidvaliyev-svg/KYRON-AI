import 'dart:convert';

import 'package:http/http.dart' as http;

class GeminiChatTurn {
  const GeminiChatTurn({required this.role, required this.text});

  /// Gemini REST roles: "user" or "model".
  final String role;
  final String text;
}

class GeminiApiException implements Exception {
  const GeminiApiException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Direct, HTTPS-only Gemini Developer API adapter.
/// The API key is sent in a request header, never in the URL or logs.
class GeminiApiClient {
  GeminiApiClient({http.Client? client})
      : _client = client ?? http.Client();

  static const defaultModel = 'gemini-3.8-flash';
  static const _baseUrl = 'https://generativelanguage.googleapis.com';
  final http.Client _client;

  Future<String> generateReply({
    required String apiKey,
    required List<GeminiChatTurn> history,
    String model = defaultModel,
  }) async {
    if (apiKey.trim().isEmpty) {
      throw const GeminiApiException('Gemini API kaliti kiritilmagan.');
    }
    if (history.isEmpty) {
      throw const GeminiApiException('Yuborish uchun xabar topilmadi.');
    }

    final uri = Uri.parse('$_baseUrl/v1beta/models/$model:generateContent');
    final response = await _client
        .post(
          uri,
          headers: <String, String>{
            'content-type': 'application/json; charset=utf-8',
            'x-goog-api-key': apiKey.trim(),
          },
          body: jsonEncode(<String, dynamic>{
            'contents': history
                .map((turn) => <String, dynamic>{
                      'role': turn.role,
                      'parts': <Map<String, String>>[
                        <String, String>{'text': turn.text},
                      ],
                    })
                .toList(growable: false),
            'generationConfig': <String, dynamic>{
              'temperature': 0.7,
              'maxOutputTokens': 2048,
            },
          }),
        )
        .timeout(const Duration(seconds: 90));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw GeminiApiException(_friendlyError(response.statusCode));
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw const GeminiApiException('Provayderdan noto‘g‘ri javob keldi.');
    }

    final candidates = decoded['candidates'];
    if (candidates is! List || candidates.isEmpty) {
      throw const GeminiApiException(
        'Model javob qaytarmadi. So‘rov xavfsizlik filtri yoki model chekloviga tushgan bo‘lishi mumkin.',
      );
    }

    final first = candidates.first;
    if (first is! Map<String, dynamic>) {
      throw const GeminiApiException('Provayder javobini o‘qib bo‘lmadi.');
    }
    final content = first['content'];
    final parts = content is Map<String, dynamic> ? content['parts'] : null;
    if (parts is! List) {
      throw const GeminiApiException('Model javobida matn topilmadi.');
    }

    final text = parts
        .whereType<Map<String, dynamic>>()
        .map((part) => part['text'])
        .whereType<String>()
        .join()
        .trim();

    if (text.isEmpty) {
      throw const GeminiApiException('Model bo‘sh javob qaytardi.');
    }
    return text;
  }

  Future<void> testConnection({
    required String apiKey,
    String model = defaultModel,
  }) async {
    final result = await generateReply(
      apiKey: apiKey,
      model: model,
      history: const <GeminiChatTurn>[
        GeminiChatTurn(role: 'user', text: 'Reply with exactly: KYRON_OK'),
      ],
    );
    if (!result.toUpperCase().contains('KYRON_OK')) {
      throw const GeminiApiException(
        'API javob berdi, ammo tekshiruv matni kutilganidek emas.',
      );
    }
  }

  String _friendlyError(int statusCode) {
    switch (statusCode) {
      case 400:
        return 'So‘rov rad etildi. Model nomi yoki API kalitini tekshiring.';
      case 401:
      case 403:
        return 'API kaliti noto‘g‘ri yoki ushbu modelga ruxsat yo‘q.';
      case 404:
        return 'Tanlangan Gemini modeli topilmadi yoki API’da mavjud emas.';
      case 429:
        return 'So‘rov limiti yoki bepul kvota tugagan. Pullik billing avtomatik yoqilmaydi.';
      case 500:
      case 502:
      case 503:
        return 'Gemini xizmati vaqtincha band. Keyinroq qayta urinib ko‘ring.';
      default:
        return 'Gemini bilan ulanishda xatolik yuz berdi (HTTP $statusCode).';
    }
  }

  void close() => _client.close();
}
