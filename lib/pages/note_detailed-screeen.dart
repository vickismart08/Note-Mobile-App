import 'package:flutter/material.dart';
import 'package:my_flutter_app/Auth/model.dart';


class NoteDetailScreen extends StatefulWidget {
  final Note note;

  const NoteDetailScreen({super.key, required this.note});

  @override
  _NoteDetailScreenState createState() => _NoteDetailScreenState();
}

class _NoteDetailScreenState extends State<NoteDetailScreen> {
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.note.content);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _extractTitle(String content) {
    if (content.trim().isEmpty) {
      return 'Untitled';
    }
    String trimmed = content.trim();
    List<String> words = trimmed.split(RegExp(r'\s+'));
    return words.isNotEmpty ? words.first.substring(0, words.first.length.clamp(0, 50)) : 'Untitled';
  }

  void _saveNote() {
    String content = _controller.text.trim();
    if (content.isNotEmpty) {
      final updatedNote = Note(
        title: _extractTitle(content),
        content: content,
      );
      Navigator.pop(context, updatedNote);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cannot save an empty note')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.note.title),
        actions: [
          TextButton(
            onPressed: _saveNote,
            child: const Text(
              'Save',
              style: TextStyle(color: Colors.black),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: TextField(
          cursorColor: const Color.fromARGB(255, 255, 206, 31),
          controller: _controller,
          maxLines: null,
          keyboardType: TextInputType.multiline,
          decoration: const InputDecoration(
            border: InputBorder.none,
            hintText: 'Edit your note here...',
            hintStyle: TextStyle(color: Colors.grey),
          ),
        ),
      ),
    );
  } 
}