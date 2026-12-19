import 'package:flutter_test/flutter_test.dart';
import 'package:fizyo_oyun/main.dart';

void main() {
  testWidgets('FizyoOyun ana sayfa acilir', (WidgetTester tester) async {
    await tester.pumpWidget(const FizyoOyunApp());
    expect(find.text('FizyoOyun'), findsOneWidget);
  });
}
