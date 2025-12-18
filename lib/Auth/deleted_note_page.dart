import 'package:flutter/material.dart';
import 'package:my_flutter_app/Auth/model.dart';
import 'package:my_flutter_app/Auth/note_storage.dart';

class DeletedNotesPage extends StatefulWidget {
  const DeletedNotesPage({super.key});

  @override
  State<DeletedNotesPage> createState() => _DeletedNotesPageState();
}

class _DeletedNotesPageState extends State<DeletedNotesPage> {
  List<Note> deletedNotes = [];

  @override
  void initState() {
    super.initState();
    _loadDeletedNotes();
  }

  Future<void> _loadDeletedNotes() async {
    deletedNotes = await NoteStorage.loadDeletedNotes();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Deleted Notes',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: deletedNotes.isEmpty
          ? const Center(child: Text('No deleted notes available'))
          : ListView.builder(
              itemCount: deletedNotes.length,
              itemBuilder: (context, index) {
                final note = deletedNotes[index];
                return ListTile(
                  title: Text(
                    note.title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(
                    note.content,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.restore, color: Colors.blue),
                    onPressed: () async {
                      await NoteStorage.restoreNote(note, context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Note "${note.title}" restored'),
                          action: SnackBarAction(
                            label: 'Undo',
                            onPressed: () async {
                              final notes = await NoteStorage.loadNotes();
                              notes.removeWhere((n) => n.title == note.title && n.content == note.content);
                              await NoteStorage.saveNotes(notes, context);
                              final deleted = await NoteStorage.loadDeletedNotes();
                              deleted.add(note);
                              await NoteStorage.saveDeletedNotes(deleted, context);
                              await _loadDeletedNotes();
                            },
                          ),
                        ),
                      );
                      await _loadDeletedNotes();
                    },
                  ),
                );
              },
            ),
            floatingActionButton: FloatingActionButton(
  onPressed: () async {
    final confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear Deleted Notes'),
        content: const Text('Are you sure you want to permanently delete all notes?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel',style: TextStyle(color: Colors.blue),),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Clear',style: TextStyle(color: Colors.blue),),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await NoteStorage.saveDeletedNotes([], context);
      await _loadDeletedNotes();
    }
  },
  backgroundColor: Colors.red,
  child: const Icon(Icons.delete_forever, color: Colors.white),
),
    );
    
  }
}