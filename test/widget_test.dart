import 'package:flutter_test/flutter_test.dart';
import 'package:kairo_finanzas/main.dart';

void main() {
  testWidgets('Carga pantalla principal', (WidgetTester tester) async {
    await tester.pumpWidget(const KairoApp());
    expect(find.text('Kairo'), findsOneWidget);
  });
}