import '../interfaces/displayable.dart';

enum Priority { low, medium, high }

abstract class BaseTask implements Displayable {
  final String id;
  String title;
  Priority priority;
  bool isCompleted;
  final DateTime createdAt;

  BaseTask({
    required this.id,
    required this.title,
    this.priority = Priority.medium,
    this.isCompleted = false,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  @override
  Map<String, dynamic> toJson();

  @override
  String get formattedDisplay;
}

class Task extends BaseTask {
  DateTime? deadline;

  Task({
    required super.id,
    required super.title,
    super.priority,
    super.isCompleted,
    super.createdAt,
    this.deadline,
  });

  @override
  Map<String, dynamic> toJson() {
    return {
      'type': 'standard',
      'id': id,
      'title': title,
      'priority': priority.name,
      'isCompleted': isCompleted,
      'createdAt': createdAt.toIso8601String(),
      'deadline': deadline?.toIso8601String(),
    };
  }

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'],
      title: json['title'],
      priority: Priority.values.byName(json['priority']),
      isCompleted: json['isCompleted'],
      createdAt: DateTime.parse(json['createdAt']),
      deadline: json['deadline'] != null ? DateTime.parse(json['deadline']) : null,
    );
  }

  @override
  String get formattedDisplay {
    final status = isCompleted ? '✅' : '⏳';
    final pColor = priority == Priority.high ? '🔴' : (priority == Priority.medium ? '🟡' : '🟢');
    final dlStr = deadline != null ? ' (Échéance: ${deadline.toString().split(' ')[0]})' : '';
    return '$status [$pColor ${priority.name.toUpperCase()}] $title $dlStr (ID: $id)';
  }
}