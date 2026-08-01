import 'task.dart';

class UrgentTask extends Task {
  final String emergencyReason;

  UrgentTask({
    required super.id,
    required super.title,
    super.isCompleted,
    super.createdAt,
    required super.deadline,
    required this.emergencyReason,
  }) : super(priority: Priority.high);

  @override
  Map<String, dynamic> toJson() {
    final json = super.toJson();
    json['type'] = 'urgent';
    json['emergencyReason'] = emergencyReason;
    return json;
  }

  factory UrgentTask.fromJson(Map<String, dynamic> json) {
    return UrgentTask(
      id: json['id'],
      title: json['title'],
      isCompleted: json['isCompleted'],
      createdAt: DateTime.parse(json['createdAt']),
      deadline: DateTime.parse(json['deadline']),
      emergencyReason: json['emergencyReason'] ?? 'Urgence non spécifiée',
    );
  }

  @override
  String get formattedDisplay {
    final status = isCompleted ? '✅' : '🚨';
    return '$status [🔥 URGENT] $title | Raison: "$emergencyReason" (Échéance: ${deadline.toString().split(' ')[0]}) (ID: $id)';
  }
}