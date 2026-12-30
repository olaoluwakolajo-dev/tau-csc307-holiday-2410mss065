
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:app2_unit_converter/models/course.dart';
import 'package:app2_unit_converter/screens/cgpa_calculator_tab.dart';

void main() {
  group('Course calculations', () {
    test('Grade A has 5 grade points', () {
      final course = Course(
        name: 'CSC 301',
        creditUnit: 3,
        grade: 'A',
      );

      expect(course.gradePoint, 5);
      expect(course.qualityPoint, 15);
    });

    test('Grade B has 4 grade points', () {
      final course = Course(
        name: 'CSC 302',
        creditUnit: 2,
        grade: 'B',
      );

      expect(course.gradePoint, 4);
      expect(course.qualityPoint, 8);
    });

    test('Grade F has zero quality points', () {
      final course = Course(
        name: 'CSC 303',
        creditUnit: 3,
        grade: 'F',
      );

      expect(course.gradePoint, 0);
      expect(course.qualityPoint, 0);
    });
  });

  group('CGPA Calculator interface', () {
    testWidgets('adds a course and calculates GPA',
            (WidgetTester tester) async {
          await tester.pumpWidget(
            const MaterialApp(
              home: Scaffold(
                body: CgpaCalculatorTab(),
              ),
            ),
          );

          final fields = find.byType(TextField);

          await tester.enterText(fields.at(0), 'CSC 301');
          await tester.enterText(fields.at(1), '3');

          final addButton = find.text('Add Course');
          await tester.ensureVisible(addButton);
          await tester.tap(addButton);
          await tester.pump();

          expect(find.text('CSC 301'), findsOneWidget);
          expect(find.text('5.00'), findsOneWidget);
        });

    testWidgets('rejects invalid credit units',
            (WidgetTester tester) async {
          await tester.pumpWidget(
            const MaterialApp(
              home: Scaffold(
                body: CgpaCalculatorTab(),
              ),
            ),
          );

          final fields = find.byType(TextField);

          await tester.enterText(fields.at(0), 'CSC 301');
          await tester.enterText(fields.at(1), '-2');

          final addButton = find.text('Add Course');
          await tester.ensureVisible(addButton);
          await tester.tap(addButton);
          await tester.pump();

          expect(
            find.text('Enter a valid positive credit unit.'),
            findsOneWidget,
          );
        });
  });
}

