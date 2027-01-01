import 'package:flutter_test/flutter_test.dart';
import 'package:kyron_ai/main.dart';

void main() {
  testWidgets('KYRON home renders core and onboarding message', (tester) async {
    await tester.pumpWidget(const KyronApp());

    expect(find.text('KYRON'), findsOneWidget);
    expect(find.text('KYRON CORE'), findsOneWidget);
    expect(find.text('Cloud AI ulanmagan'), findsOneWidget);
  });
}
