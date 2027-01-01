import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kyron_ai/features/chat/chat_screen.dart';
import 'package:kyron_ai/main.dart';

void main() {
  testWidgets('KYRON dashboard renders the core and honest cloud status', (tester) async {
    await tester.pumpWidget(const KyronApp());
    await tester.pump(const Duration(milliseconds: 700));

    expect(find.text('KYRON'), findsOneWidget);
    expect(find.text('Boshqaruv markazi'), findsWidgets);
    expect(find.text('KYRON NEURAL CORE'), findsOneWidget);
    expect(find.text('AI PROVIDER NOT CONNECTED'), findsOneWidget);
  });

  testWidgets('dashboard quick action opens the chat section', (tester) async {
    await tester.pumpWidget(const KyronApp());
    await tester.pump(const Duration(milliseconds: 650));

    await tester.ensureVisible(find.text('Yangi chat'));
    await tester.pumpAndSettle(const Duration(milliseconds: 30));
    await tester.tap(find.text('Yangi chat'));
    await tester.pump(const Duration(milliseconds: 450));

    expect(find.text('Chief Agent'), findsOneWidget);
    expect(find.text('Nimani birgalikda bajaramiz?'), findsOneWidget);
  });

  testWidgets('chat accepts a message without fabricating an AI response', (tester) async {
    await tester.pumpWidget(const TestChatHost());
    await tester.pump();

    expect(find.text('Nimani birgalikda bajaramiz?'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Salom KYRON');
    await tester.tap(find.byTooltip('Xabar yuborish'));
    await tester.pumpAndSettle();

    expect(find.text('Salom KYRON'), findsOneWidget);
    expect(find.textContaining('soxta AI javobini'), findsOneWidget);

  });
}

class TestChatHost extends StatelessWidget {
  const TestChatHost({super.key});

  @override
  Widget build(BuildContext context) => const MaterialApp(
        home: Scaffold(
          body: ChatScreen(onConnectProvider: _noop),
        ),
      );
}

void _noop() {}
