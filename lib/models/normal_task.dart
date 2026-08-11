import 'package:task_manager/models/priority.dart';
import 'package:task_manager/models/task.dart';

class NormalTask extends Task {
  @override
  String get type => 'normal';

  NormalTask.newTask(
    int id,
    String title,
    Priority priority, [
    DateTime? deadline,
  ]) : super(id, title, priority, DateTime.now(), false, deadline);

  NormalTask.fromJson(Map<String, dynamic> json)
    : super(
        json['id'] as int,
        json['title'] as String,
        _priorityFromJson(json['priority']),
        DateTime.parse(json['createdAt'] as String),
        json['isDone'] as bool? ?? false,
        json['deadline'] != null
            ? DateTime.parse(json['deadline'] as String)
            : null,
      );

  static Priority _priorityFromJson(dynamic value) {
    return switch (value as String?) {
      'high' => Priority.high,
      'medium' => Priority.medium,
      'low' => Priority.low,
      _ => Priority.medium,
    };
  }
}
