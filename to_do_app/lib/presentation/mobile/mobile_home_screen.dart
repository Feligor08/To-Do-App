// lib/presentation/mobile/mobile_home_screen.dart

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../data/task_model.dart';
import '../../logic/ai_categorizer.dart';

class MobileHomeScreen extends StatefulWidget {
  const MobileHomeScreen({super.key});

  @override
  State<MobileHomeScreen> createState() => _MobileHomeScreenState();
}

class _MobileHomeScreenState extends State<MobileHomeScreen> {
  final List<Task> _tasks = [];
  final TextEditingController _textController = TextEditingController();

  // Wird einmalig aufgerufen, wenn die App startet
  @override
  void initState() {
    super.initState();
    _loadTasks(); // Lädt die gespeicherten Aufgaben
  }

  // --- NEU: Speicher-Logik ---
  
  // Lädt Aufgaben aus dem lokalen Speicher
  Future<void> _loadTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final String? tasksString = prefs.getString('saved_tasks');
    
    if (tasksString != null) {
      final List<dynamic> decodedTasks = jsonDecode(tasksString);
      setState(() {
        for (var item in decodedTasks) {
          _tasks.add(Task.fromJson(item));
        }
      });
    }
  }

  // Speichert die aktuelle Liste auf dem Gerät
  Future<void> _saveTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final String encodedTasks = jsonEncode(_tasks.map((t) => t.toJson()).toList());
    await prefs.setString('saved_tasks', encodedTasks);
  }

  // --- Ende Speicher-Logik ---

  void _addTask() {
    final title = _textController.text;
    if (title.trim().isEmpty) return;

    final category = AICategorizer.detectCategory(title);

    final newTask = Task(
      id: DateTime.now().toString(),
      title: title,
      category: category,
      dueDate: DateTime.now(),
    );

    setState(() {
      _tasks.add(newTask);
    });

    _textController.clear();
    _saveTasks(); // Speichern, nachdem eine Aufgabe hinzugefügt wurde
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Meine Aufgaben'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _textController,
                    decoration: const InputDecoration(
                      hintText: 'Neue Aufgabe...',
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: (_) => _addTask(),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.add_circle, size: 48, color: Colors.deepPurple),
                  onPressed: _addTask,
                ),
              ],
            ),
          ),
          
          Expanded(
            child: ListView.builder(
              itemCount: _tasks.length,
              itemBuilder: (context, index) {
                final task = _tasks[index];
                
                // NEU: Dismissible für die Swipe-to-Delete Geste
                return Dismissible(
                  key: Key(task.id),
                  direction: DismissDirection.endToStart, // Nur von rechts nach links wischen
                  
                  // Der rote Hintergrund, der beim Wischen erscheint
                  background: Container(
                    color: Colors.red,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    child: const Icon(Icons.delete, color: Colors.white, size: 30),
                  ),
                  
                  // Die Aktion, wenn komplett gewischt wurde
                  onDismissed: (direction) {
                    setState(() {
                      _tasks.removeAt(index);
                    });
                    _saveTasks(); // Speichern, nachdem gelöscht wurde
                    
                    // Eine kleine Info-Meldung unten am Rand
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('${task.title} gelöscht')),
                    );
                  },
                  
                  // Die eigentliche Aufgaben-Karte
                  child: Card(
                    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: ListTile(
                      leading: Checkbox(
                        value: task.isCompleted,
                        onChanged: (bool? value) {
                          setState(() {
                            _tasks[index] = task.copyWith(isCompleted: value);
                          });
                          _saveTasks(); // Speichern, wenn abgehakt wurde
                        },
                      ),
                      title: Text(
                        task.title,
                        style: TextStyle(
                          decoration: task.isCompleted ? TextDecoration.lineThrough : null,
                        ),
                      ),
                      subtitle: Text(
                        'Kategorie: ${task.category}',
                        style: const TextStyle(color: Colors.deepPurple, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}