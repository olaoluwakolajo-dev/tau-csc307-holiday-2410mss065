
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:app4_notes_app/screens/home_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Future<void> openHome(WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: HomeScreen(),
      ),
    );

    await tester.pumpAndSettle();
  }

  // Scroll an item into view before tapping it.
  Future<void> tapVisible(
      WidgetTester tester,
      Finder finder,
      ) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> createEntry(
      WidgetTester tester, {
        required String title,
        required String body,
        bool isTask = false,
      }) async {
    await tapVisible(tester, find.text('New Entry'));

    if (isTask) {
      await tapVisible(tester, find.text('Task'));
    }

    final fields = find.byType(TextField);

    await tester.enterText(fields.at(0), title);
    await tester.enterText(fields.at(1), body);

    final saveButton = find.text('Save Entry');

    await tapVisible(tester, saveButton);
  }

  group('Home Screen Widget Tests', () {

    testWidgets('displays the empty dashboard',
            (WidgetTester tester) async {
          await openHome(tester);

          expect(find.text('My Workspace'), findsOneWidget);
          expect(find.text('Your space,'), findsOneWidget);
          expect(
            find.text('Your workspace is empty'),
            findsOneWidget,
          );
        });

    testWidgets('creates and searches for a note',
            (WidgetTester tester) async {
          await openHome(tester);

          await createEntry(
            tester,
            title: 'Study Flutter',
            body: 'Practise shared preferences.',
          );

          expect(find.text('Study Flutter'), findsOneWidget);

          final searchField = find.byType(TextField).first;

          await tester.enterText(
            searchField,
            'shared preferences',
          );
          await tester.pumpAndSettle();

          expect(find.text('Study Flutter'), findsOneWidget);

          await tester.enterText(
            searchField,
            'Unknown subject',
          );
          await tester.pumpAndSettle();

          expect(
            find.text('No matching entries'),
            findsOneWidget,
          );
        });

    testWidgets('pins and unpins a note',
            (WidgetTester tester) async {
          await openHome(tester);

          await createEntry(
            tester,
            title: 'Important Note',
            body: 'Remember this information.',
          );

          final menu = find.byType(PopupMenuButton<String>).first;

          await tapVisible(tester, menu);

          expect(find.text('Pin'), findsOneWidget);

          await tapVisible(tester, find.text('Pin'));

          expect(
            find.byIcon(Icons.push_pin_rounded),
            findsOneWidget,
          );

          final updatedMenu =
              find.byType(PopupMenuButton<String>).first;

          await tapVisible(tester, updatedMenu);

          expect(find.text('Unpin'), findsOneWidget);

          await tapVisible(tester, find.text('Unpin'));

          expect(
            find.byIcon(Icons.push_pin_rounded),
            findsNothing,
          );
        });

    testWidgets('completes and reopens a task',
            (WidgetTester tester) async {
          await openHome(tester);

          await createEntry(
            tester,
            title: 'Submit Assignment',
            body: 'Upload my project.',
            isTask: true,
          );

          expect(
            find.text('Submit Assignment'),
            findsOneWidget,
          );

          final checkbox = find.byType(Checkbox).first;

          await tester.ensureVisible(checkbox);
          await tester.pumpAndSettle();

          var checkboxWidget = tester.widget<Checkbox>(checkbox);

          expect(checkboxWidget.value, false);

          await tester.tap(checkbox);
          await tester.pumpAndSettle();

          checkboxWidget = tester.widget<Checkbox>(checkbox);

          expect(checkboxWidget.value, true);

          await tester.ensureVisible(checkbox);
          await tester.pumpAndSettle();

          await tester.tap(checkbox);
          await tester.pumpAndSettle();

          checkboxWidget = tester.widget<Checkbox>(checkbox);

          expect(checkboxWidget.value, false);
        });

    testWidgets('deletes a note and restores it with Undo',
            (WidgetTester tester) async {
          await openHome(tester);

          await createEntry(
            tester,
            title: 'Temporary Note',
            body: 'Testing deletion and undo.',
          );

          final menu = find.byType(PopupMenuButton<String>).first;

          await tapVisible(tester, menu);

          expect(find.text('Delete'), findsOneWidget);

          await tapVisible(tester, find.text('Delete'));

          expect(find.text('Temporary Note'), findsNothing);
          expect(find.text('UNDO'), findsOneWidget);

          await tapVisible(tester, find.text('UNDO'));

          expect(
            find.text('Temporary Note'),
            findsOneWidget,
          );
        });

    testWidgets('edits an existing note',
            (WidgetTester tester) async {
          await openHome(tester);

          await createEntry(
            tester,
            title: 'Original Note',
            body: 'Original description.',
          );

          final originalTitle = find.text('Original Note');

          await tapVisible(tester, originalTitle);

          final fields = find.byType(TextField);

          await tester.enterText(
            fields.at(0),
            'Updated Note',
          );

          final saveButton = find.text('Save Changes');

          await tapVisible(tester, saveButton);

          expect(find.text('Updated Note'), findsOneWidget);
          expect(find.text('Original Note'), findsNothing);
        });
  });
}
