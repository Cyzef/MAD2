import 'package:flutter_test/flutter_test.dart';
import 'package:manish/main.dart';

void main() {
  testWidgets('App launches successfully', (WidgetTester tester) async {
    await tester.pumpWidget(const SnakApp());
    expect(find.text('SNAK'), findsOneWidget);
  });
}
