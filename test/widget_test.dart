import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:kyron_ai/features/chat/chat_history_store.dart';
import 'package:kyron_ai/features/chat/chat_screen.dart';
import 'package:kyron_ai/features/tools/offline_tools_screen.dart';
import 'package:kyron_ai/features/live/kyron_live_island.dart';
import 'package:kyron_ai/features/live/live_monitor_screen.dart';
import 'package:kyron_ai/main.dart';

void main() {
  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('kyron/network'), (call) async => <String, Object>{
          'validated': true,
          'transport': 'wifi',
          'metered': false,
        });
    SharedPreferences.setMockInitialValues(<String, Object>{
      'kyron.first_run.completed.v1': true,
    });
  });
  test('local tasks round-trip through JSON', () {
    final original = LocalTask(title: 'Vazifani tugatish', done: true);
    final restored = LocalTask.fromJson(original.toJson());
    expect(restored.title, original.title);
    expect(restored.done, isTrue);
  });

  test('chat history records round-trip through JSON', () {
    final original = ChatMessageRecord(
      text: 'Sinov xabari',
      role: 'user',
      createdAt: DateTime(2027, 1, 1, 13, 0),
    );
    final restored = ChatMessageRecord.fromJson(original.toJson());

    expect(restored.text, original.text);
    expect(restored.role, original.role);
    expect(restored.createdAt, original.createdAt);
  });

  testWidgets('KYRON dashboard renders the core and honest cloud status', (tester) async {
    await tester.pumpWidget(const KyronApp());
    await tester.pump(const Duration(milliseconds: 700));

    expect(find.text('KYRON  /  AI WORKSPACE'), findsOneWidget);
    expect(find.text('Boshqaruv markazi'), findsWidgets);
    expect(find.text('KYRON NEURAL CORE'), findsOneWidget);
    expect(find.text('AI PROVIDER NOT CONNECTED'), findsOneWidget);
  });

  testWidgets('Live Island expands and exposes capture and overlay actions', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(
        body: Align(
          alignment: Alignment.bottomRight,
          child: KyronLiveIsland(
            onOpenVoice: _noop,
            onOpenChat: _noop,
            onOpenMonitor: _noop,
          ),
        ),
      ),
    ));

    await tester.tap(find.text('LIVE'));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('KYRON LIVE'), findsOneWidget);
    expect(find.text('Live Monitor'), findsOneWidget);
    expect(find.text('Ekranni ulash'), findsOneWidget);
    expect(find.text('Boshqa ilovalarda ko‘rsatish'), findsOneWidget);
    expect(find.text('FOCUS TIMER'), findsOneWidget);
    expect(find.text('25:00'), findsOneWidget);
  });

  testWidgets('Live Monitor keeps OCR unavailable until screen capture is active', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: LiveMonitorScreen()));

    expect(find.text('SCREEN SESSION OFF'), findsOneWidget);
    expect(find.text('Ekranni ulash'), findsOneWidget);
    expect(find.text('Ekrandagi matnni tanish (offline)'), findsOneWidget);
    final ocrButton = tester.widget<OutlinedButton>(
      find.widgetWithText(OutlinedButton, 'Ekrandagi matnni tanish (offline)'),
    );
    expect(ocrButton.onPressed, isNull);
  });

  testWidgets('dashboard quick action opens the chat section', (tester) async {
    await tester.pumpWidget(const KyronApp());
    await tester.pump(const Duration(milliseconds: 650));

    await tester.ensureVisible(find.text('Yangi chat'));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tap(find.text('Yangi chat'));
    await tester.pump(const Duration(milliseconds: 1200));

    expect(find.text('KYRON Chat'), findsOneWidget);
  });

  testWidgets('chat stores a message without fabricating an AI response', (tester) async {
    final store = _MemoryChatHistoryStore();
    await tester.pumpWidget(TestChatHost(store: store));
    await tester.pumpAndSettle();

    expect(find.text('Nimani birgalikda bajaramiz?'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Salom KYRON');
    await tester.testTextInput.receiveAction(TextInputAction.send);
    await tester.pumpAndSettle();

    expect(find.text('Salom KYRON'), findsOneWidget);
    expect(store.messages.where((message) => message.role == 'user').length, 1);
    expect(
      store.messages.any((message) => message.text.contains('Cloud AI hozircha faollashtirilmagan')),
      isTrue,
    );
  });

  testWidgets('chat restores previously saved messages', (tester) async {
    final store = _MemoryChatHistoryStore()
      ..messages = <ChatMessageRecord>[
        ChatMessageRecord(
          text: 'Oldindan saqlangan xabar',
          role: 'user',
          createdAt: DateTime(2026, 12, 31, 12),
        ),
      ];

    await tester.pumpWidget(TestChatHost(store: store));
    await tester.pumpAndSettle();

    expect(find.text('Oldindan saqlangan xabar'), findsOneWidget);
  });
}

class TestChatHost extends StatelessWidget {
  const TestChatHost({super.key, required this.store});

  final ChatHistoryStore store;

  @override
  Widget build(BuildContext context) => MaterialApp(
        home: Scaffold(
          body: ChatScreen(
            onConnectProvider: _noop,
            historyStore: store,
          ),
        ),
      );
}

class _MemoryChatHistoryStore implements ChatHistoryStore {
  List<ChatMessageRecord> messages = <ChatMessageRecord>[];

  @override
  Future<List<ChatMessageRecord>> load() async =>
      List<ChatMessageRecord>.of(messages);

  @override
  Future<void> save(List<ChatMessageRecord> value) async {
    messages = List<ChatMessageRecord>.of(value);
  }

  @override
  Future<void> clear() async {
    messages.clear();
  }
}

void _noop() {}
