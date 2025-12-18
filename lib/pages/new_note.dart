import 'package:flutter/material.dart';
//import 'package:my_flutter_app/Auth/model.dart';

class NewNotePage extends StatefulWidget {
  final Function(String) onSave;

  const NewNotePage({super.key, required this.onSave});

  @override
  _NewNotePageState createState() => _NewNotePageState();
}

class _NewNotePageState extends State<NewNotePage> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  // String _extractTitle(String content) {
  //   if (content.trim().isEmpty) {
  //     return 'Untitled';
  //   }
  //   String trimmed = content.trim();
  //   List<String> words = trimmed.split(RegExp(r'\s+'));
  //   return words.isNotEmpty ? words.first.substring(0, words.first.length.clamp(0, 50)) : 'Untitled';
  // }

  void _saveNote() {
    String content = _controller.text.trim();
    if (content.isNotEmpty) {
      widget.onSave(content);
      _controller.clear();
      Navigator.pop(context);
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
        title: const Text(
          "New Note",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: GestureDetector(
        onTap: () {
          _focusNode.requestFocus();
        },
        child: Container(
          padding: const EdgeInsets.all(16.0),
          width: double.infinity,
          height: double.infinity,
          child: TextField(
            controller: _controller,
            focusNode: _focusNode,
            maxLines: null,
            keyboardType: TextInputType.multiline,
            style: const TextStyle(fontSize: 18.0),
            cursorColor: const Color.fromARGB(255, 255, 206, 31),
            decoration: const InputDecoration(
              border: InputBorder.none,
              hintText: 'Enter your note here...',
              hintStyle: TextStyle(color: Colors.grey),
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _saveNote,
        tooltip: 'Save Note',
        backgroundColor: const Color.fromARGB(255, 255, 206, 31),
        child: const Text(
          'Save',
          style: TextStyle(color: Colors.white),
        ),
      ),
    );
  }
}