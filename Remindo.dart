import 'package:flutter/material.dart';

void main() {
  runApp(RemindoApp());
}

// COLORS
class AppColors {
  static const primary = Color(#31331f);
  static const secondary = Color(0xFF567C8D);
  static const background = Color(0xFFF5EFEB);
  static const white = Color(0xFFFFFFFF);
  static const accent = Color(0xFFC8D0E6);
}

// MODEL
class Task {
  String title;
  String description;
  String priority;
  bool isDone;

  Task({
    required this.title,
    required this.description,
    required this.priority,
    this.isDone = false,
  });
}

// MAIN APP
class RemindoApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Remindo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: AppColors.background,
        fontFamily: 'Arial',
      ),
      home: HomeScreen(),
    );
  }
}

// HOME SCREEN
class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Task> tasks = [];

  void addTask(Task task) {
    setState(() {
      tasks.add(task);
    });
  }

  void toggleTask(int index) {
    setState(() {
      tasks[index].isDone = !tasks[index].isDone;
    });
  }

  Color getPriorityColor(String priority) {
    switch (priority) {
      case "High":
        return Colors.red;
      case "Medium":
        return Colors.orange;
      default:
        return Colors.green;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Remindo"),
        backgroundColor: AppColors.primary,
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.secondary,
        child: Icon(Icons.add),
        onPressed: () async {
          final newTask = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => AddTaskScreen()),
          );

          if (newTask != null) {
            addTask(newTask);
          }
        },
      ),
      body: tasks.isEmpty
          ? Center(
              child: Text(
                "No Tasks Yet 😴",
                style: TextStyle(color: AppColors.primary, fontSize: 18),
              ),
            )
          : ListView.builder(
              itemCount: tasks.length,
              itemBuilder: (context, index) {
                final task = tasks[index];

                return Card( 
                  color: AppColors.white,
                  margin: EdgeInsets.all(10),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: getPriorityColor(task.priority),
                      child: Text(task.priority[0]),
                    ),
                    title: Text(
                      task.title,
                      style: TextStyle(
                        decoration:
                            task.isDone ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    subtitle: Text(task.description),
                    trailing: Checkbox(
                      value: task.isDone,
                      activeColor: AppColors.secondary,
                      onChanged: (_) => toggleTask(index),
                    ),
                  ),
                );
              },
            ),
    );
  }
}

// ADD TASK SCREEN
class AddTaskScreen extends StatefulWidget {
  @override
  _AddTaskScreenState createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  final titleController = TextEditingController();
  final descController = TextEditingController();
  String priority = "Low";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Add Task"),
        backgroundColor: AppColors.primary,
      ),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: titleController,
              decoration: InputDecoration(
                labelText: "Title",
                filled: true,
                fillColor: AppColors.white,
              ),
            ),
            SizedBox(height: 10),
            TextField(
              controller: descController,
              decoration: InputDecoration(
                labelText: "Description",
                filled: true,
                fillColor: AppColors.white,
              ),
            ),
            SizedBox(height: 20),

            // PRIORITY DROPDOWN
            DropdownButtonFormField<String>(
              value: priority,
              decoration: InputDecoration(
                filled: true,
                fillColor: AppColors.white,
              ),
              items: ["High", "Medium", "Low"]
                  .map((p) => DropdownMenuItem(
                        value: p,
                        child: Text(p),
                      ))
                  .toList(),
              onChanged: (value) {
                setState(() {
                  priority = value!;
                });
              },
            ),

            SizedBox(height: 20),

            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.secondary,
                padding: EdgeInsets.symmetric(horizontal: 40, vertical: 15),
              ),
              onPressed: () {
                if (titleController.text.isNotEmpty) {
                  Navigator.pop(
                    context,
                    Task(
                      title: titleController.text,
                      description: descController.text,
                      priority: priority,
                    ),
                  );
                }
              },
              child: Text("Add Task"),
            )
          ],
        ),
      ),
    );
  }
} 
