import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/task_models.dart';
import '../services/api_services.dart';

class TaskProvider with ChangeNotifier {
  final User? user;
  List<TaskItem> _tasks = [];
  bool _isLoading = false;

  TaskProvider(this.user) {
    if (user != null) fetchTasks();
  }

  List<TaskItem> get tasks => _tasks;
  bool get isLoading => _isLoading;

  Future<String> _getToken() async => await user?.getIdToken() ?? '';

  Future<void> fetchTasks() async {
    if (user == null) return;
    _isLoading = true;
    notifyListeners();

    final token = await _getToken();
    _tasks = await ApiService.fetchTasks(user!.uid, token);

    _isLoading = false;
    notifyListeners();
  }

  Future<void> addTask(String title) async {
    if (user == null) return;
    final token = await _getToken();
    final newId = await ApiService.addTask(user!.uid, token, title);
    _tasks.add(TaskItem(id: newId, title: title));
    notifyListeners();
  }

  Future<void> editTask(String id, String newTitle) async {
    if (user == null) return;
    final token = await _getToken();
    await ApiService.updateTask(user!.uid, token, id, {'title': newTitle});
    final index = _tasks.indexWhere((t) => t.id == id);
    if (index >= 0) {
      _tasks[index].title = newTitle;
      notifyListeners();
    }
  }

  Future<void> toggleComplete(String id, bool currentStatus) async {
    if (user == null) return;
    final token = await _getToken();
    await ApiService.updateTask(user!.uid, token, id, {'isCompleted': !currentStatus});
    final index = _tasks.indexWhere((t) => t.id == id);
    if (index >= 0) {
      _tasks[index].isCompleted = !currentStatus;
      notifyListeners();
    }
  }

  Future<void> deleteTask(String id) async {
    if (user == null) return;
    final token = await _getToken();
    await ApiService.deleteTask(user!.uid, token, id);
    _tasks.removeWhere((t) => t.id == id);
    notifyListeners();
  }
}