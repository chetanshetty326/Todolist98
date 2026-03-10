import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/task_models.dart';

class ApiService {
  // Replace with your actual Firebase project ID
  static const String _baseUrl = "https://taskapp-c0fc1-default-rtdb.asia-southeast1.firebasedatabase.app/tasks";

  static Future<List<TaskItem>> fetchTasks(String userId, String token) async {
    final response = await http.get(Uri.parse('$_baseUrl/$userId.json?auth=$token'));
    if (response.statusCode == 200 && response.body != 'null') {
      final data = json.decode(response.body) as Map<String, dynamic>;
      return data.entries.map((e) => TaskItem.fromJson(e.key, e.value)).toList();
    }
    return [];
  }

  static Future<String> addTask(String userId, String token, String title) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/$userId.json?auth=$token'),
      body: json.encode({'title': title, 'isCompleted': false}),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      final Map<String, dynamic> data = json.decode(response.body);
      // Safely returns the ID or an empty string, completely preventing the Null error
      return data['name']?.toString() ?? "";
    } else {
      throw Exception('Failed to add task: ${response.statusCode}');
    }
  }

  static Future<void> updateTask(String userId, String token, String taskId, Map<String, dynamic> data) async {
    await http.patch(
      Uri.parse('$_baseUrl/$userId/$taskId.json?auth=$token'),
      body: json.encode(data),
    );
  }

  static Future<void> deleteTask(String userId, String token, String taskId) async {
    await http.delete(Uri.parse('$_baseUrl/$userId/$taskId.json?auth=$token'));
  }
}