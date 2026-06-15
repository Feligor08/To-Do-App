// lib/presentation/desktop/desktop_home_screen.dart

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../data/task_model.dart';
import '../../logic/ai_categorizer.dart';

class DesktopHomeScreen extends StatefulWidget {
  const DesktopHomeScreen({super.key});

  @override
  State<DesktopHomeScreen> createState() => _DesktopHomeScreenState();
}

class _DesktopHomeScreenState extends State<DesktopHomeScreen> {
  final List<Task> _tasks = [];
  final TextEditingController _textController = TextEditingController();
  
  // Hält fest, welche Kategorie in der Sidebar gerade ausgewählt ist
  String _selectedCategory = 'Alle';

  // Liste aller verfügbaren Kategorien für die Seitenleiste
  final List<String> _categories = [
    'Alle',
    'Allgemein',
    'Ausbildung & IT',
    'Freizeit & Gaming',
    'Einkauf',
    'Beziehung & Soziales'
  ];

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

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

  Future<void> _saveTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final String encodedTasks = jsonEncode(_tasks.map((t) => t.toJson()).toList());
    await prefs.setString('saved_tasks', encodedTasks);
  }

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
    _saveTasks();
  }

  @override
  Widget build(BuildContext context) {
    // Filtert die Aufgaben basierend auf der Auswahl in der Sidebar
    final filteredTasks = _selectedCategory == 'Alle'
        ? _tasks
        : _tasks.where((task) => task.category == _selectedCategory).toList();

    return Scaffold(
      body: Row(
        children: [
          // 1. DIE SIDEBAR (Linke Spalte)
          Container(
            width: 280,
            color: Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(0.5),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.all(24.0),
                  child: Text(
                    'To-Do-App',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.deepPurple),
                  ),
                ),
                const Divider(),
                Expanded(
                  child: ListView.builder(
                    itemCount: _categories.length,
                    itemBuilder: (context, index) {
                      final category = _categories[index];
                      final isSelected = _selectedCategory == category;
                      
                      // Zählt, wie viele offene Aufgaben in dieser Kategorie existieren
                      final taskCount = category == 'Alle'
                          ? _tasks.where((t) => !t.isCompleted).length
                          : _tasks.where((t) => t.category == category && !t.isCompleted).length;

                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        child: ListTile(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          tileColor: isSelected ? Theme.of(context).colorScheme.primaryContainer : null,
                          title: Text(
                            category,
                            style: TextStyle(
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                            ),
                          ),
                          trailing: Chip(
                            label: Text('$taskCount', style: const TextStyle(fontSize: 12)),
                            backgroundColor: Colors.transparent,
                          ),
                          onTap: () {
                            setState(() {
                              _selectedCategory = category;
                            });
                          },
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),

          // 2. DER HAUPTINHALT (Rechte Spalte)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(32.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _selectedCategory,
                    style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 24),
                  
                  // Eingabefeld optimiert für Desktop (Breit und mit direktem Fokus)
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _textController,
                          decoration: const InputDecoration(
                            hintText: 'Neue Aufgabe hinzufügen... (Drücke Enter)',
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.add),
                          ),
                          onSubmitted: (_) => _addTask(),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  
                  // Aufgaben-Liste
                  Expanded(
                    child: filteredTasks.isEmpty
                        ? const Center(child: Text('Keine Aufgaben in dieser Kategorie.'))
                        : ListView.builder(
                            itemCount: filteredTasks.length,
                            itemBuilder: (context, index) {
                              final task = filteredTasks[index];
                              
                              return Card(
                                margin: const EdgeInsets.symmetric(vertical: 6),
                                child: ListTile(
                                  leading: Checkbox(
                                    value: task.isCompleted,
                                    onChanged: (bool? value) {
                                      setState(() {
                                        // Finde die originale Aufgabe in der Hauptliste und aktualisiere sie
                                        final origIndex = _tasks.indexWhere((t) => t.id == task.id);
                                        _tasks[origIndex] = task.copyWith(isCompleted: value);
                                      });
                                      _saveTasks();
                                    },
                                  ),
                                  title: Text(
                                    task.title,
                                    style: TextStyle(
                                      decoration: task.isCompleted ? TextDecoration.lineThrough : null,
                                    ),
                                  ),
                                  // Zeigt die Kategorie nur an, wenn "Alle" ausgewählt ist
                                  subtitle: _selectedCategory == 'Alle' 
                                      ? Text(task.category, style: const TextStyle(color: Colors.deepPurple))
                                      : null,
                                  trailing: IconButton(
                                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                                    onPressed: () {
                                      setState(() {
                                        _tasks.removeWhere((t) => t.id == task.id);
                                      });
                                      _saveTasks();
                                    },
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}