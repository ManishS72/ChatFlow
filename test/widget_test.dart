import 'package:flutter_test/flutter_test.dart';
import 'package:chatflow/main.dart';

void main() {
  testWidgets('ChatFlow app launches successfully', (WidgetTester tester) async {
    await tester.pumpWidget(MyApp());

    expect(find.text('ChatFlow'), findsWidgets);
  });
}
