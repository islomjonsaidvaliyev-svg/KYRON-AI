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

  testWidgets('chat accepts a message without fabricating an AI response', (tester) async {
    await tester.view.setPhysicalSize(const Size(390, 844));
    await tester.view.setDevicePixelRatio(1);
    await tester.pumpWidget(const TestChatHost());
    await tester.pump();

    expect(find.text('Nimani birgalikda bajaramiz?'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Salom KYRON');
    await tester.tap(find.byTooltip('Xabar yuborish'));
    await tester.pumpAndSettle();

    expect(find.text('Salom KYRON'), findsOneWidget);
    expect(find.textContaining('soxta AI javobini'), findsOneWidget);

    await tester.view.resetPhysicalSize();
    await tester.view.resetDevicePixelRatio();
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
