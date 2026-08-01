import 'dart:convert';
import 'dart:io';
import '../models/task.dart';
import '../models/urgent_task.dart';
import '../exceptions/task_exceptions.dart';
import 'repository_interface.dart';

class JsonTaskRepository implements Repository<Task> {
  final String filePath;
  List<Task> _tasks = [];

  JsonTaskRepository([this.filePath = 'tasks.json']);

  Future<void> init() async {
    final file = File(filePath);
    if (await file.exists()) {
      try {
        final content = await file.readAsString();
        if (content.trim().isEmpty) {
          _tasks = [];
          return;
        }
        final List<dynamic> jsonList = jsonDecode(content);
        _tasks = jsonList.map((json) {
          if (json['type'] == 'urgent') {
            return UrgentTask.fromJson(json);
          }
          return Task.fromJson(json);
        }).toList();
      } catch (e) {
        throw InvalidTaskDataException('Impossible de lire le fichier JSON: $e');
      }
    } else {
      _tasks = [];
      await save();
    }
  }

  @override
  Future<void> add(Task item) async {
    _tasks.add(item);
    await save();
  }

  @override
  Future<List<Task>> getAll() async {
    return List.unmodifiable(_tasks);
  }

  @override
  Future<Task?> getById(String id) async {
    try {
      return _tasks.firstWhere((t) => t.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> update(Task item) async {
    final index = _tasks.indexWhere((t) => t.id == item.id);
    if (index == -1) {
      throw TaskNotFoundException(item.id);
    }
    _tasks[index] = item;
    await save();
  }

  @override
  Future<void> delete(String id) async {
    final index = _tasks.indexWhere((t) => t.id == id);
    if (index == -1) {
      throw TaskNotFoundException(id);
    }
    _tasks.removeAt(index);
    await save();
  }

  @override
  Future<void> save() async {
    final file = File(filePath);
    final jsonContent = jsonEncode(_tasks.map((t) => t.toJson()).toList());
    await file.writeAsString(jsonContent);
  }
}