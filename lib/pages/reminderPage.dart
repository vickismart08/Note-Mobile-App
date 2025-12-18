import 'package:flutter/material.dart';
import 'package:my_flutter_app/Auth/model.dart';
import 'package:my_flutter_app/Auth/note_storage.dart';
import 'package:my_flutter_app/pages/new_reminderPage.dart';
import 'package:my_flutter_app/services/theme_provider.dart';
import 'package:provider/provider.dart';

class ReminderPage extends StatefulWidget {
  const ReminderPage({super.key});

  @override
  State<ReminderPage> createState() => _ReminderPageState();
}

class _ReminderPageState extends State<ReminderPage> with TickerProviderStateMixin  {
  List<Reminder> reminders = [];
    late AnimationController _listAnimationController;
  late AnimationController _fabAnimationController;
  late Animation<double> _fabScaleAnimation;

  @override
  void initState() {
    super.initState();
    _loadReminders();
    _listAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..forward();
    _fabAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _fabScaleAnimation = Tween<double>(begin: 0.9, end: 1.0).animate(
      CurvedAnimation(parent: _fabAnimationController, curve: Curves.easeInOut),
    );
    _fabAnimationController.forward();
  }

  @override
  void dispose() {
    _listAnimationController.dispose();
    _fabAnimationController.dispose();
    super.dispose();
  }

  Future<void> _loadReminders() async {
    try {
      reminders = await NoteStorage.loadReminders();
      setState(() {});
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading reminders: $e')),
      );
    }
  }

  Future<void> _deleteReminder(int index, BuildContext context) async {
    final reminderToDelete = reminders[index];
    setState(() {
      reminders.removeAt(index);
    });
    try {
      await NoteStorage.saveReminders(reminders, context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error saving reminders: $e')),
      );
      setState(() {
        reminders.insert(index, reminderToDelete);
      });
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Reminder "${reminderToDelete.title}" deleted'),
        backgroundColor: const Color.fromARGB(255, 255, 206, 31),
        action: SnackBarAction(
          label: 'Undo',
          textColor: Colors.black,
          onPressed: () async {
            setState(() {
              reminders.add(reminderToDelete);
            });
            try {
              await NoteStorage.saveReminders(reminders, context);
            } catch (e) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Error undoing delete: $e')),
              );
            }
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;
    final title = 'Reminders ${isDarkMode ? '' : ''}';

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDarkMode
                ? [Colors.grey[850]!, Colors.black]
                : [Colors.lightBlue[50]!, Colors.white],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: Icon(Icons.arrow_back, color: isDarkMode ? Colors.white70 : Colors.black87),
                      onPressed: () => Navigator.pop(context),
                    ),
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w600,
                        color: isDarkMode ? Colors.white : Colors.black87,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.refresh, color: Color.fromARGB(255, 255, 206, 31)),
                      onPressed: () => _loadReminders(),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
                  child: reminders.isEmpty
                      ? const Center(
                          child: Text(
                            'No reminders available',
                            style: TextStyle(fontSize: 18, color: Colors.grey),
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.only(bottom: 80),
                          itemCount: reminders.length,
                          itemBuilder: (context, index) {
                            final reminder = reminders[index];
                            return AnimatedBuilder(
                              animation: _listAnimationController,
                              builder: (context, child) {
                                final animationValue = _listAnimationController.value;
                                final delay = index * 0.1;
                                final opacity = (animationValue - delay).clamp(0.0, 1.0);
                                return Opacity(
                                  opacity: opacity,
                                  child: Transform.translate(
                                    offset: Offset(0.0, (1.0 - opacity) * 50),
                                    child: child,
                                  ),
                                );
                              },
                              child: Padding(
                                padding: const EdgeInsets.symmetric(vertical: 6.0),
                                child: Card(
                                  elevation: 6,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                  color: isDarkMode ? Colors.grey[800] : Colors.white,
                                  child: Dismissible(
                                    key: Key(reminder.title + reminder.dateTime.toIso8601String()),
                                    direction: DismissDirection.endToStart,
                                    background: Container(
                                      decoration: BoxDecoration(
                                        color: Colors.red,
                                        borderRadius: BorderRadius.circular(15),
                                      ),
                                      alignment: Alignment.centerRight,
                                      padding: const EdgeInsets.only(right: 20.0),
                                      child: const Row(
                                        mainAxisAlignment: MainAxisAlignment.end,
                                        children: [
                                          Text(
                                            'Delete',
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          SizedBox(width: 10),
                                          Icon(Icons.delete, color: Colors.white),
                                        ],
                                      ),
                                    ),
                                    onDismissed: (direction) async {
                                      await _deleteReminder(index, context);
                                    },
                                    child: ListTile(
                                      contentPadding: const EdgeInsets.all(16.0),
                                      leading: CircleAvatar(
                                        radius: 20,
                                        backgroundColor: const Color.fromARGB(255, 255, 206, 31),
                                        child: Text(
                                          reminder.title[0].toUpperCase(),
                                          style: const TextStyle(
                                            color: Colors.black,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      title: Text(
                                        reminder.title,
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w500,
                                          color: isDarkMode ? Colors.white : Colors.black87,
                                        ),
                                      ),
                                      subtitle: Text(
                                        '${reminder.description}\n${DateTime.now().year == reminder.dateTime.year && DateTime.now().month == reminder.dateTime.month && DateTime.now().day == reminder.dateTime.day ? 'Today' : '${reminder.dateTime.day}/${reminder.dateTime.month}/${reminder.dateTime.year}'} ${reminder.dateTime.hour.toString().padLeft(2, '0')}:${reminder.dateTime.minute.toString().padLeft(2, '0')}',
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: GestureDetector(
        onTap: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => NewReminderPage(
                onSave: (title, description, dateTime) async {
                  setState(() {
                    reminders.add(Reminder(
                      title: title,
                      description: description,
                      dateTime: dateTime,
                    ));
                  });
                  await NoteStorage.saveReminders(reminders, context);
                },
              ),
            ),
          );
          await _loadReminders();
        },
        child: AnimatedBuilder(
          animation: _fabAnimationController,
          builder: (context, child) {
            return Transform.scale(
              scale: _fabScaleAnimation.value,
              child: Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: const Color.fromARGB(255, 255, 206, 31),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 10,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(Icons.add, color: Colors.black, size: 30),
              ),
            );
          },
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }
}