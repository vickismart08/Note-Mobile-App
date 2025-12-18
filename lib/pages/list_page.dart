import 'package:flutter/material.dart';
import 'package:my_flutter_app/pages/new_note.dart';
import 'package:my_flutter_app/pages/note_detailed-screeen.dart';
import 'package:my_flutter_app/Auth/model.dart';
import 'package:my_flutter_app/Auth/note_storage.dart';

class ListPage extends StatefulWidget {
  const ListPage({super.key});

  @override
  State<ListPage> createState() => _ListPageState();
}

class _ListPageState extends State<ListPage> {
  List<Note> notes = [];

  @override
  void initState() {
    super.initState();
    _loadNotes();
  }

  Future<void> _loadNotes() async {
    notes = await NoteStorage.loadNotes();
    setState(() {});
  }

  Future<void> _deleteNote(int index, BuildContext context) async {
    final noteToDelete = notes[index];
    setState(() {
      notes.removeAt(index);
    });
    await NoteStorage.saveNotes(notes, context);
    final deletedNotes = await NoteStorage.loadDeletedNotes();
    deletedNotes.add(noteToDelete);
    await NoteStorage.saveDeletedNotes(deletedNotes, context);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Note "${noteToDelete.title}" deleted'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () async {
            setState(() {
              notes.add(noteToDelete);
            });
            await NoteStorage.saveNotes(notes, context);
            final deletedNotes = await NoteStorage.loadDeletedNotes();
            deletedNotes.removeWhere((note) =>
                note.title == noteToDelete.title &&
                note.content == noteToDelete.content);
            await NoteStorage.saveDeletedNotes(deletedNotes, context);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'My Notes',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: notes.isEmpty
          ? const Center(child: Text('No notes available'))
          : ListView.builder(
              itemCount: notes.length,
              itemBuilder: (context, index) {
                final note = notes[index];
                return Dismissible(
                  key: Key(
                      note.title + note.content), // Unique key for each note
                  direction: DismissDirection.endToStart, // Swipe right to left
                  background: Container(
                    color: Colors.red,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20.0),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          'Delete',
                          style: TextStyle(
                              color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                        SizedBox(width: 10),
                        Icon(Icons.delete, color: Colors.white),
                      ],
                    ),
                  ),
                  onDismissed: (direction) async {
                    await _deleteNote(index, context);
                  },
                  confirmDismiss: (direction) async {
                    return await showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('Delete Note'),
                        content: const Text(
                            'Are you sure you want to delete this note?'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context, false),
                            child: const Text(
                              'Cancel',
                              style: TextStyle(color: Colors.blue),
                            ),
                          ),
                          TextButton(
                            onPressed: () => Navigator.pop(context, true),
                            child: const Text(
                              'Delete',
                              style: TextStyle(color: Colors.blue),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                  child: ListTile(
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
                    onTap: () async {
                      final updatedNote = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => NoteDetailScreen(note: note),
                        ),
                      );
                      if (updatedNote != null) {
                        setState(() {
                          notes[index] = updatedNote;
                        });
                        await NoteStorage.saveNotes(notes, context);
                      }
                    },
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => NewNotePage(
                onSave: (content) async {
                  setState(() {
                    final title =
                        content.trim().split(RegExp(r'\s+')).isNotEmpty
                            ? content.trim().split(RegExp(r'\s+')).first
                            : 'Untitled';
                    notes.add(Note(title: title, content: content));
                  });
                  await NoteStorage.saveNotes(notes, context);
                },
              ),
            ),
          );
          await _loadNotes(); // Reload notes to ensure consistency
        },
        backgroundColor: const Color.fromARGB(255, 255, 206, 31),
        child: const Icon(
          Icons.add,
          color: Colors.white,
        ),
      ),
    );
  }
}
