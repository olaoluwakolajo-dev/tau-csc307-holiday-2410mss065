
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:app4_notes_app/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Notes dashboard displays correctly',
          (WidgetTester tester) async {
        await tester.pumpWidget(const NotesTaskApp());
        await tester.pumpAndSettle();

        expect(find.text('My Workspace'), findsOneWidget);
        expect(find.text('Your space,'), findsOneWidget);
        expect(find.text('beautifully organized.'), findsOneWidget);
        expect(find.text('Your workspace is empty'), findsOneWidget);
      });
}
