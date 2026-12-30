
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/note.dart';

class StorageService {
  static const String _notesKey = 'saved_notes';

  // Load all saved notes from local storage.
  Future<List<Note>> loadNotes() async {
    final preferences = await SharedPreferences.getInstance();

    final savedData = preferences.getString(_notesKey);

    if (savedData == null || savedData.isEmpty) {
      return [];
    }

    try {
      final List<dynamic> decodedData = jsonDecode(savedData);

      return decodedData.map((item) {
        return Note.fromJson(
          Map<String, dynamic>.from(item as Map),
        );
      }).toList();
    } catch (error) {
      // Return an empty list if stored data cannot be read.
      return [];
    }
  }

  // Save the complete list of notes as JSON.
  Future<bool> saveNotes(List<Note> notes) async {
    final preferences = await SharedPreferences.getInstance();

    final encodedData = jsonEncode(
      notes.map((note) => note.toJson()).toList(),
    );

    return preferences.setString(_notesKey, encodedData);
  }

  // Remove all saved notes.
  Future<bool> clearNotes() async {
    final preferences = await SharedPreferences.getInstance();

    return preferences.remove(_notesKey);
  }
}

