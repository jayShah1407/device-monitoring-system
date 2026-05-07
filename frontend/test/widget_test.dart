import 'package:flutter_test/flutter_test.dart';

import 'package:mobile/main.dart';

void main() {
  testWidgets('App boots and renders title', (WidgetTester tester) async {
    await tester.pumpWidget(const DeviceMonitorApp());
    expect(find.text('Device Monitor'), findsOneWidget);
  });
}
