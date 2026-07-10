import 'package:flutter_test/flutter_test.dart';
import 'package:vamos_app/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const VamosApp());
    expect(find.byType(VamosApp), findsOneWidget);
  });
}
