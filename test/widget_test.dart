import 'package:flutter_test/flutter_test.dart';
import 'package:zoolfast/main.dart';

void main() {
  testWidgets('ZoolFast splash renders', (tester) async {
    await tester.pumpWidget(const ZoolFastApp());
    expect(find.text('ZoolFast'), findsOneWidget);
    expect(find.text('ابدأ الآن'), findsOneWidget);
  });
}
