import 'package:flutter/material.dart';
import 'dart:async';

class Task {
  final String title;
  final String description;
  final DateTime dueDate;

  Task({required this.title, required this.description, required this.dueDate});

  @override
  String toString() {
    return 'Task: $title\nDescription: $description\nDue: ${dueDate.toString().split(' ')[0]}';
  }
}

List<Task> _tasks = [];

Future<List<Task>> loadTasks() async {
  print('Loading tasks from database...');
  await Future.delayed(Duration(seconds: 2)); // Simulate network delay
  _tasks = [
    Task(
      title: 'Sample Task 1',
      description: 'Complete assignment',
      dueDate: DateTime(2026, 3, 30),
    ),
    Task(
      title: 'Sample Task 2',
      description: 'Review code',
      dueDate: DateTime(2026, 4, 1),
    ),
  ];
  print('Tasks loaded successfully.');
  return _tasks;
}

Future<bool> addTask(Task task) async {
  print('Saving task: ${task.title}');
  await Future.delayed(Duration(seconds: 1)); // Simulate save delay
  _tasks.add(task);
  print('Task saved.');
  return true;
}

void main() => runApp(MyApp());

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Task Reminder App',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: TaskReminderScreen(),
    );
  }
}

class TaskReminderScreen extends StatefulWidget {
  @override
  _TaskReminderScreenState createState() => _TaskReminderScreenState();
}

class _TaskReminderScreenState extends State<TaskReminderScreen> {
  List<Task> tasks = [];
  bool isLoading = false;
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  DateTime selectedDate = DateTime.now();

  Future<void> _loadTasks() async {
    setState(() => isLoading = true);
    tasks = await loadTasks();
    setState(() => isLoading = false);
  }

  Future<void> _addTask() async {
    if (_titleController.text.isEmpty || _descController.text.isEmpty) return;
    final task = Task(
      title: _titleController.text,
      description: _descController.text,
      dueDate: selectedDate,
    );
    await addTask(task);
    _titleController.clear();
    _descController.clear();
    setState(() {});
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Task added!')));
  }

  Future<void> _selectDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime(2027),
    );
    if (date != null) setState(() => selectedDate = date);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Task Reminder App')),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              children: [
                TextField(
                  controller: _titleController,
                  decoration: InputDecoration(labelText: 'Title'),
                ),
                TextField(
                  controller: _descController,
                  decoration: InputDecoration(labelText: 'Description'),
                ),
                Row(
                  children: [
                    Text('Due Date: ${selectedDate.toString().split(' ')[0]}'),
                    ElevatedButton(
                      onPressed: _selectDate,
                      child: Text('Pick Date'),
                    ),
                  ],
                ),
                ElevatedButton(onPressed: _addTask, child: Text('Add Task')),
              ],
            ),
          ),
          ElevatedButton(onPressed: _loadTasks, child: Text('Load Tasks')),
          Expanded(
            child: isLoading
                ? Center(child: CircularProgressIndicator())
                : ListView.builder(
                    itemCount: tasks.length,
                    itemBuilder: (context, index) {
                      final task = tasks[index];
                      return ListTile(
                        title: Text(task.title),
                        subtitle: Text(
                          task.description +
                              '\nDue: ${task.dueDate.toString().split(' ')[0]}',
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
