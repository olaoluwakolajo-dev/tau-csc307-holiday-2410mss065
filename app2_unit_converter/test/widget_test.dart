
import 'package:flutter_test/flutter_test.dart';
import 'package:app2_unit_converter/main.dart';

void main() {
  testWidgets('Smart Calculator displays both tabs',
          (WidgetTester tester) async {
        await tester.pumpWidget(const SmartCalculatorApp());

        expect(find.text('Smart Calculator'), findsOneWidget);
        expect(find.text('Unit Converter'), findsOneWidget);
        expect(find.text('CGPA Calculator'), findsWidgets);
      });
}