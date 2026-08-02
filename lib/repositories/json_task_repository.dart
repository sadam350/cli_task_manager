import 'dart:convert';
import 'dart:io';
import '../models/task.dart';
import '../models/urgent_task.dart';
import '../exceptions/task_exceptions.dart';
import 'repository_interface.dart';


/// Implémentation générique d'un dépôt basatif sur un fichier JSON.
class JsonTaskRepository<T extends BaseTask> implements Repository<T> {
  final String filePath;
  List<T> _tasks = [];

  JsonTaskRepository([this.filePath = 'tasks.json']);

  /// Initialise et charge les données depuis le fichier JSON.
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
          if (json is! Map<String, dynamic>) {
            throw InvalidTaskDataException('Chaque élément du tableau JSON doit être un objet.');
          }
          if (json['type'] == 'urgent') {
            return UrgentTask.fromJson(json) as T;
          }
          return Task.fromJson(json) as T;
        }).toList();
      } on FileSystemException catch (e) {
        throw TaskFileAccessException('Erreur d\'accès au fichier $filePath: ${e.message}');
      } on FormatException catch (e) {
        throw InvalidTaskDataException('Format JSON corrompu dans $filePath: ${e.message}');
      } catch (e) {
        throw InvalidTaskDataException('Impossible de lire ou d\'analyser le fichier JSON: $e');
      }
    } else {
      _tasks = [];
      await save();
    }
  }

  @override
  Future<void> add(T item) async {
    final existingIndex = _tasks.indexWhere((t) => t.id == item.id);
    if (existingIndex != -1) {
      throw TaskAlreadyExistsException(item.id);
    }
    _tasks.add(item);
    await save();
  }

  @override
  Future<List<T>> getAll() async {
    return List<T>.unmodifiable(_tasks);
  }

  @override
  Future<T?> getById(String id) async {
    try {
      return _tasks.firstWhere((t) => t.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> update(T item) async {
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
    try {
      final file = File(filePath);
      final jsonContent = jsonEncode(_tasks.map((t) => t.toJson()).toList());
      await file.writeAsString(jsonContent);
    } on FileSystemException catch (e) {
      throw TaskFileAccessException('Impossible d\'écrire dans le fichier $filePath: ${e.message}');
    }
  }
}