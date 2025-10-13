import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart'; //  Add for store date
import '../models/note_model.dart';
import 'package:uuid/uuid.dart';

class NoteProvider extends ChangeNotifier {
  final List<Note> _notes = [];
  final Box _box = Hive.box('notesBox'); //  Open Hive box

  NoteProvider() {
    _loadNotes(); //  Load notes at startup
  }

  List<Note> get notes => List.unmodifiable(_notes.reversed);

  //  Load saved notes from Hive
  void _loadNotes() {
    final data = _box.values.toList();
    _notes.clear();
    for (var item in data) {
      _notes.add(Note.fromMap(Map<String, dynamic>.from(item)));
    }
    notifyListeners();
  }

  //  Save all notes to Hive
  Future<void> _saveNotes() async {
    await _box.clear();
    for (var note in _notes) {
      await _box.add(note.toMap());
    }
  }

  void addNote({required String title, required String content}) {
    final note = Note(id: const Uuid().v4(), title: title, content: content);
    _notes.add(note);
    _saveNotes(); //  Save after adding
    notifyListeners();
  }

  void deleteNote(String id) {
    _notes.removeWhere((n) => n.id == id);
    _saveNotes(); //  Save after delete
    notifyListeners();
  }

  Note? getById(String id) {
    try {
      return _notes.firstWhere((n) => n.id == id);
    } catch (_) {
      return null;
    }
  }

  void updateNote(Note updatedNote) {
    final index = _notes.indexWhere((note) => note.id == updatedNote.id);
    if (index != -1) {
      _notes[index] = updatedNote;
      _saveNotes(); //  Save after update
      notifyListeners();
    }
  }

  void toggleFavorite(String id) {
    final index = _notes.indexWhere((note) => note.id == id);
    if (index != -1) {
      _notes[index].isFavorite = !_notes[index].isFavorite;
      _saveNotes(); //  Save favorite status
      notifyListeners();
    }
  }
}
