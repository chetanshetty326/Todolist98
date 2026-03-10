import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/task_provider.dart';
import '../models/task_models.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _showTaskDialog(BuildContext context, {TaskItem? task}) {
    final controller = TextEditingController(text: task?.title ?? '');
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(task == null ? 'Add Task' : 'Edit Task'),
        content: TextField(controller: controller, decoration: const InputDecoration(hintText: 'Task Title')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                if (task == null) {
                  Provider.of<TaskProvider>(context, listen: false).addTask(controller.text);
                } else {
                  Provider.of<TaskProvider>(context, listen: false).editTask(task.id, controller.text);
                }
                Navigator.pop(context);
              }
            },
            child: const Text('Save'),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final taskProvider = Provider.of<TaskProvider>(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Tasks'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => Provider.of<AuthProvider>(context, listen: false).logout(),
          )
        ],
      ),
      body: taskProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: 600,
          ),
          child: ListView.builder(
            itemCount: taskProvider.tasks.length,
            itemBuilder: (context, index) {
              final task = taskProvider.tasks[index];
              return ListTile(
                leading: Checkbox(
                  value: task.isCompleted,
                  onChanged: (_) => taskProvider.toggleComplete(task.id, task.isCompleted),
                ),
                title: Text(
                    task.title,
                    style: TextStyle(decoration: task.isCompleted ? TextDecoration.lineThrough : null)
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(icon: const Icon(Icons.edit, color: Colors.blue), onPressed: () => _showTaskDialog(context, task: task)),
                    IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => taskProvider.deleteTask(task.id)),
                  ],
                ),
              );
            },
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showTaskDialog(context),
        child: const Icon(Icons.add),
      ),
    );
  }
}