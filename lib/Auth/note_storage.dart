import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:my_flutter_app/Auth/model.dart';

class NoteStorage {
  static const String _notesKey = 'notes';
  static const String _deletedNotesKey = 'deleted_notes';
  static const String _remindersKey = 'reminders';

  static Future<void> saveNotes(List<Note> notes, BuildContext context) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final notesJson = notes.map((note) => jsonEncode(note.toJson())).toList();
      await prefs.setStringList(_notesKey, notesJson);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to save notes: $e')),
      );
    }
  }

  static Future<List<Note>> loadNotes() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final notesJson = prefs.getStringList(_notesKey) ?? [];
      return notesJson.map((json) => Note.fromJson(jsonDecode(json))).toList();
    } catch (e) {
      print('Error loading notes: $e');
      return [];
    }
  }

  static Future<void> saveDeletedNotes(List<Note> deletedNotes, BuildContext context) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final notesJson = deletedNotes.map((note) => jsonEncode(note.toJson())).toList();
      await prefs.setStringList(_deletedNotesKey, notesJson);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to save deleted notes: $e')),
      );
    }
  }

  static Future<List<Note>> loadDeletedNotes() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final notesJson = prefs.getStringList(_deletedNotesKey) ?? [];
      return notesJson.map((json) => Note.fromJson(jsonDecode(json))).toList();
    } catch (e) {
      print('Error loading deleted notes: $e');
      return [];
    }
  }

  static Future<void> restoreNote(Note note, BuildContext context) async {
    try {
      final deletedNotes = await loadDeletedNotes();
      deletedNotes.removeWhere((n) => n.title == note.title && n.content == note.content);
      await saveDeletedNotes(deletedNotes, context);
      final notes = await loadNotes();
      notes.add(note);
      await saveNotes(notes, context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to restore note: $e')),
      );
    }
  }

  static Future<void> saveReminders(List<Reminder> reminders, BuildContext context) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final remindersJson = reminders.map((reminder) => jsonEncode(reminder.toJson())).toList();
      await prefs.setStringList(_remindersKey, remindersJson);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to save reminders: $e')),
      );
    }
  }

  static Future<List<Reminder>> loadReminders() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final remindersJson = prefs.getStringList(_remindersKey) ?? [];
      return remindersJson.map((json) => Reminder.fromJson(jsonDecode(json))).toList();
    } catch (e) {
      print('Error loading reminders: $e');
      return [];
    }
  }
}