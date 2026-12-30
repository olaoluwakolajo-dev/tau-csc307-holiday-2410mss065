
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:app4_notes_app/models/note.dart';
import 'package:app4_notes_app/services/storage_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late StorageService storage;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    storage = StorageService();
  });

  group('Storage Service Tests', () {
    test('returns an empty list when no notes are saved', () async {
      final notes = await storage.loadNotes();

      expect(notes, isEmpty);
    });

    test('saves and retrieves a note', () async {
      final note = Note.create(
        title: 'Study Flutter',
        body: 'Practise local storage.',
      );

      await storage.saveNotes([note]);

      final savedNotes = await storage.loadNotes();

      expect(savedNotes.length, 1);
      expect(savedNotes.first.title, 'Study Flutter');
      expect(savedNotes.first.body, 'Practise local storage.');
    });

    test('preserves pinned and task status', () async {
      final task = Note.create(
        title: 'Submit Assignment',
        body: 'Upload the project to GitHub.',
        isTask: true,
      ).copyWith(
        isPinned: true,
        isCompleted: true,
      );

      await storage.saveNotes([task]);

      final restored = await storage.loadNotes();

      expect(restored.first.isTask, true);
      expect(restored.first.isPinned, true);
      expect(restored.first.isCompleted, true);
    });

    test('saves and retrieves multiple notes', () async {
      final notes = [
        Note.create(title: 'First Note', body: 'First content'),
        Note.create(title: 'Second Note', body: 'Second content'),
        Note.create(title: 'Third Note', body: 'Third content'),
      ];

      await storage.saveNotes(notes);

      final restored = await storage.loadNotes();

      expect(restored.length, 3);
      expect(restored[1].title, 'Second Note');
    });

    test('clears all saved notes', () async {
      final note = Note.create(
        title: 'Temporary Note',
        body: 'This will be deleted.',
      );

      await storage.saveNotes([note]);

      await storage.clearNotes();

      final restored = await storage.loadNotes();

      expect(restored, isEmpty);
    });
  });
}
