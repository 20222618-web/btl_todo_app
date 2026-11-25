import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'mo_hinh_cong_viec.dart';

class TaskStorageService {
  static const String _storageKey = 'btl_todo_app_tasks_v2';

  // Lưu danh sách công việc
  static Future<void> saveTasks(List<Task> tasks) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonList = tasks.map((t) => t.toMap()).toList();
      await prefs.setString(_storageKey, json.encode(jsonList));
    } catch (_) {}
  }

  // Tải danh sách công việc
  static Future<List<Task>> loadTasks() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final rawData = prefs.getString(_storageKey);
      if (rawData == null || rawData.isEmpty) return [];

      final List<dynamic> decoded = json.decode(rawData);
      return decoded.map((item) => Task.fromMap(item as Map<String, dynamic>)).toList();
    } catch (_) {
      return [];
    }
  }
}