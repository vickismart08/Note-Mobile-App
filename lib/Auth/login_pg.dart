import 'package:flutter/material.dart';
import 'package:my_flutter_app/Auth/deleted_note_page.dart';
import 'package:my_flutter_app/Auth/note.dart';
import 'package:my_flutter_app/Auth/note_storage.dart';
import 'package:my_flutter_app/Auth/reminder.dart';
import 'package:my_flutter_app/pages/list_page.dart';
import 'package:my_flutter_app/pages/new_note.dart';
import 'package:my_flutter_app/pages/reminderPage.dart';
import 'package:my_flutter_app/screens/Settings.dart';  
import 'package:my_flutter_app/services/theme_provider.dart';
import 'package:provider/provider.dart';

class LoginPg extends StatefulWidget {
  const LoginPg({super.key});
  @override
  State<LoginPg> createState() => _LoginPgState();
}

class _LoginPgState extends State<LoginPg> {

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(builder: (
      context,
      themeProvider,
      child,
    ) {
      return Scaffold(
        //backgroundColor: ,
        appBar: AppBar(
          elevation: 0,
        ),
        drawer: Drawer(
          child: Padding(
            padding: const EdgeInsets.only(left: 25.0),
            child: Column(
              children: [
                SizedBox(
                  height: 150,
                ),
                ListTile(
                  leading: Icon(Icons.home),
                  title: Text('Home'),
                  onTap: () => Navigator.pop(context),
                ),
                ListTile(
                    leading: Icon(Icons.settings),
                    title: Text('Settings'),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(context,
                          MaterialPageRoute(builder: (context) => Settings()));
                    }),
                    ListTile(
                  leading: Icon(Icons.delete),
                  title: Text('Deleted Notes'),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(context, MaterialPageRoute(builder: (context) => DeletedNotesPage()));
                  },
                ),
              ],
            ),
          ),
        ),
        body: SingleChildScrollView(
          child: Column(
            children: [
              SizedBox(
                height: 50,
              ),
              Center(
                child: Container(
                  height: 250,
                  width: 200,
                  decoration: BoxDecoration(
                      //color: Colors.black,
                      image: DecorationImage(
                          image:
                              AssetImage('lib/assets/images/sticky-note.png'))),
                ),
              ),
              SizedBox(
                height: 10,
              ),
              Text(
                'NotePad',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 30),
              ),
              SizedBox(
                height: 30,
              ),
              Text(
                'Welcome, let\'s make note together....',
                style: TextStyle(
                    //color: Colors.white,
                    fontStyle: FontStyle.italic,
                    fontSize: 18),
              ),
              SizedBox(
                height: 80,
              ),
              ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => ListPage()),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                      fixedSize: Size(200, 50),
                      // backgroundColor: Colors.black,
                      shadowColor: Colors.grey),
                  child: Text(
                    'Notes',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      //color: Colors.white
                    ),
                  )),
              SizedBox(
                height: 30,
              ),
              ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => ReminderPage()),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                      fixedSize: Size(200, 50),
                      // backgroundColor: Colors.black,
                      shadowColor: Colors.grey),
                  child: Text(
                    'Reminder',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      // color: Colors.white
                    ),
                  )),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => NewNotePage(
                  onSave: (note) async {
                   final title = note.trim().split(RegExp(r'\s+')).isNotEmpty
                        ? note.trim().split(RegExp(r'\s+')).first
                        : 'Untitled';
                    final newNote = Note(title: title, content: note);
                    final notes = await NoteStorage.loadNotes();
                    notes.add(newNote);
                    await NoteStorage.saveNotes(notes, context);
                  },
                ),
              ),
            );
          },
          backgroundColor: const Color.fromARGB(255, 255, 206, 31),
          tooltip: "Add note",
          child: Icon(
            Icons.add,
            color: Colors.white,
          ),
        ),
      );
    });
  }
}
