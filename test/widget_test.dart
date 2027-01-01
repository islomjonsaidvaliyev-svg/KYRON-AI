import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kyron_ai/main.dart';

void main() {
  testWidgets('KYRON dashboard renders the core and honest cloud status', (tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    await tester.pumpWidget(const KyronApp());
    await tester.pump(const Duration(milliseconds: 700));

    expect(find.text('KYRON'), findsOneWidget);
    expect(find.text('Boshqaruv markazi'), findsWidgets);
    expect(find.text('KYRON NEURAL CORE'), findsOneWidget);
    expect(find.text('AI PROVIDER NOT CONNECTED'), findsOneWidget);

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}
