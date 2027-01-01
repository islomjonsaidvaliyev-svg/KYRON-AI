import 'package:flutter_test/flutter_test.dart';
import 'package:kyron_ai/main.dart';

void main() {
  testWidgets('KYRON dashboard renders the core and honest cloud status', (tester) async {
    await tester.view.setPhysicalSize(const Size(800, 1200));
    await tester.view.setDevicePixelRatio(1);
    await tester.pumpWidget(const KyronApp());
    await tester.pump(const Duration(milliseconds: 700));

    expect(find.text('KYRON'), findsOneWidget);
    expect(find.text('Boshqaruv markazi'), findsOneWidget);
    expect(find.text('KYRON NEURAL CORE'), findsOneWidget);
    expect(find.text('AI PROVIDER NOT CONNECTED'), findsOneWidget);

    await tester.view.resetPhysicalSize();
    await tester.view.resetDevicePixelRatio();
  });
}
