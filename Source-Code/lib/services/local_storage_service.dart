import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Centralized local persistence service for CivicLock using SharedPreferences.
/// Handles JSON-backed CRUD operations for meetings, tasks, and milestones.
class LocalStorageService {
  const LocalStorageService._();

  static const String meetingsKey = 'saved_meetings';
  static const String tasksKey = 'saved_tasks';
  static const String milestonesKey = 'saved_milestones';

  static Future<List<Map<String, dynamic>>> _loadList(String key) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(key) ?? <String>[];
    final items = <Map<String, dynamic>>[];
    for (final entry in raw) {
      try {
        items.add(Map<String, dynamic>.from(jsonDecode(entry) as Map));
      } catch (_) {}
    }
    return items;
  }

  static Future<void> _saveList(String key, List<Map<String, dynamic>> items) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      key,
      items.map(jsonEncode).toList(),
    );
  }

  // Meetings CRUD
  static Future<List<Map<String, dynamic>>> loadMeetings() => _loadList(meetingsKey);

  static Future<void> addMeeting(Map<String, dynamic> meeting) async {
    final items = await loadMeetings();
    items.add(meeting);
    await _saveList(meetingsKey, items);
  }

  static Future<void> updateMeeting(int index, Map<String, dynamic> meeting) async {
    final items = await loadMeetings();
    if (index < 0 || index >= items.length) return;
    items[index] = meeting;
    await _saveList(meetingsKey, items);
  }

  static Future<void> deleteMeeting(int index) async {
    final items = await loadMeetings();
    if (index < 0 || index >= items.length) return;
    items.removeAt(index);
    await _saveList(meetingsKey, items);
  }

  // Tasks CRUD
  static Future<List<Map<String, dynamic>>> loadTasks() => _loadList(tasksKey);

  static Future<void> saveTasks(List<Map<String, dynamic>> tasks) =>
      _saveList(tasksKey, tasks);

  static Future<void> addTask(Map<String, dynamic> task) async {
    final items = await loadTasks();
    items.add(task);
    await _saveList(tasksKey, items);
  }

  static Future<void> updateTask(int index, Map<String, dynamic> task) async {
    final items = await loadTasks();
    if (index < 0 || index >= items.length) return;
    items[index] = task;
    await _saveList(tasksKey, items);
  }

  static Future<void> deleteTask(int index) async {
    final items = await loadTasks();
    if (index < 0 || index >= items.length) return;
    items.removeAt(index);
    await _saveList(tasksKey, items);
  }

  // Milestones CRUD
  static Future<List<Map<String, dynamic>>> loadMilestones() => _loadList(milestonesKey);

  static Future<void> saveMilestones(List<Map<String, dynamic>> milestones) =>
      _saveList(milestonesKey, milestones);

  static Future<void> addMilestone(Map<String, dynamic> milestone) async {
    final items = await loadMilestones();
    items.add(milestone);
    await _saveList(milestonesKey, items);
  }

  static Future<void> updateMilestone(int index, Map<String, dynamic> milestone) async {
    final items = await loadMilestones();
    if (index < 0 || index >= items.length) return;
    items[index] = milestone;
    await _saveList(milestonesKey, items);
  }

  static Future<void> deleteMilestone(int index) async {
    final items = await loadMilestones();
    if (index < 0 || index >= items.length) return;
    items.removeAt(index);
    await _saveList(milestonesKey, items);
  }
}
