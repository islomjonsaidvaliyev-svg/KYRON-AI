import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class ChatMessageRecord {
  const ChatMessageRecord({
    required this.text,
    required this.role,
    required this.createdAt,
  });

  final String text;
  final String role;
  final DateTime createdAt;

  Map<String, Object?> toJson() => <String, Object?>{
        'text': text,
        'role': role,
        'createdAt': createdAt.millisecondsSinceEpoch,
      };

  factory ChatMessageRecord.fromJson(Map<String, dynamic> json) {
    final text = json['text'];
    final role = json['role'];
    final createdAt = json['createdAt'];
    if (text is! String ||
        role is! String ||
        createdAt is! int ||
        !<String>{'user', 'system'}.contains(role)) {
      throw const FormatException('Invalid chat history record');
    }
    return ChatMessageRecord(
      text: text,
      role: role,
      createdAt: DateTime.fromMillisecondsSinceEpoch(createdAt),
    );
  }
}

abstract interface class ChatHistoryStore {
  Future<List<ChatMessageRecord>> load();
  Future<void> save(List<ChatMessageRecord> messages);
  Future<void> clear();
}

class SharedPreferencesChatHistoryStore implements ChatHistoryStore {
  SharedPreferencesChatHistoryStore({SharedPreferences? preferences})
      : _preferences = preferences;


  static const _storageKey = 'kyron.chat.history.v1';
  static const _maxMessages = 300;
  final SharedPreferences? _preferences;

  Future<SharedPreferences> _store() async =>
      _preferences ?? await SharedPreferences.getInstance();

  @override
  Future<List<ChatMessageRecord>> load() async {
    final preferences = await _store();
    final encoded = preferences.getStringList(_storageKey);
    if (encoded == null || encoded.isEmpty) return <ChatMessageRecord>[];

    final records = <ChatMessageRecord>[];
    for (final item in encoded) {
      try {
        final decoded = jsonDecode(item);
        if (decoded is Map<String, dynamic>) {
          records.add(ChatMessageRecord.fromJson(decoded));
        }
      } on FormatException {
        // Ignore a damaged record; keep the rest of the conversation.
      } on TypeError {
        // Ignore a damaged record; keep the rest of the conversation.
      }
    }
    return records;
  }

  @override
  Future<void> save(List<ChatMessageRecord> messages) async {
    final recent = messages.length > _maxMessages
        ? messages.sublist(messages.length - _maxMessages)
        : messages;
    final preferences = await _store();
    await preferences.setStringList(
      _storageKey,
      recent.map((message) => jsonEncode(message.toJson())).toList(),
    );
  }

  @override
  Future<void> clear() async {
    final preferences = await _store();
    await preferences.remove(_storageKey);
  }
}
