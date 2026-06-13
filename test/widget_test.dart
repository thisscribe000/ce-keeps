import 'package:flutter_test/flutter_test.dart';
import 'package:ce_keeps/app.dart';

void main() {
  testWidgets('App renders', (WidgetTester tester) async {
    await tester.pumpWidget(const CEKeepsApp());
    expect(find.text('CE Keeps'), findsOneWidget);
  });
}
