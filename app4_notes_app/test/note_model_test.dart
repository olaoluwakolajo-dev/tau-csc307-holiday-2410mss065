
import 'package:flutter_test/flutter_test.dart';
import 'package:app4_notes_app/models/note.dart';

void main() {
  group('Note Model Tests', () {
    test('creates a note with correct information', () {
      final note = Note.create(
        title: 'Study Mathematics',
        body: 'Revise calculus.',
      );

      expect(note.title, 'Study Mathematics');
      expect(note.body, 'Revise calculus.');
      expect(note.isTask, false);
      expect(note.isPinned, false);
      expect(note.isCompleted, false);
      expect(note.id, isNotEmpty);
      expect(note.createdAt, note.updatedAt);
    });

    test('creates a task correctly', () {
      final task = Note.create(
        title: 'Complete Assignment',
        body: 'Submit the Flutter project.',
        isTask: true,
      );

      expect(task.isTask, true);
      expect(task.isCompleted, false);
    });

    test('converts a note to JSON and restores it', () {
      final original = Note(
        id: 'note-001',
        title: 'CSC 307',
        body: 'Mobile App Development',
        createdAt: DateTime(2026, 12, 30, 10),
        updatedAt: DateTime(2026, 12, 30, 11),
        isPinned: true,
        isCompleted: true,
        isTask: true,
      );

      final restored = Note.fromJson(original.toJson());

      expect(restored.id, original.id);
      expect(restored.title, original.title);
      expect(restored.body, original.body);
      expect(restored.createdAt, original.createdAt);
      expect(restored.updatedAt, original.updatedAt);
      expect(restored.isPinned, true);
      expect(restored.isCompleted, true);
      expect(restored.isTask, true);
    });

    test('updates a note without losing its original ID', () {
      final original = Note.create(
        title: 'Original Title',
        body: 'Original Content',
      );

      final updated = original.copyWith(
        title: 'Updated Title',
        isPinned: true,
        updatedAt: DateTime.now(),
      );

      expect(updated.id, original.id);
      expect(updated.title, 'Updated Title');
      expect(updated.body, original.body);
      expect(updated.isPinned, true);
      expect(original.title, 'Original Title');
      expect(original.isPinned, false);
    });

    test('marks a task as completed', () {
      final task = Note.create(
        title: 'Submit Project',
        body: 'Upload to GitHub.',
        isTask: true,
      );

      final completed = task.copyWith(
        isCompleted: true,
      );

      expect(completed.isCompleted, true);
      expect(completed.isTask, true);
    });
  });
}

