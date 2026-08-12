import 'package:test/test.dart';

import 'package:task_manager/models/priority.dart';
import 'package:task_manager/models/urgent_task.dart';

void main() {
  group('UrgentTask', () {
    test('creates an urgent task', () {
      final task = UrgentTask.newTask(1, 'Emergency');

      expect(task.id, equals(1));
      expect(task.title, equals('Emergency'));
      expect(task.type, equals('urgent'));
    });

    test('always has high priority', () {
      final task = UrgentTask.newTask(2, 'Urgent task');

      expect(task.priority, equals(Priority.high));
    });

    test('starts as not completed', () {
      final task = UrgentTask.newTask(3, 'Urgent');

      expect(task.isDone, isFalse);
    });

    test('supports deadline', () {
      final deadline = DateTime(2026, 12, 31);

      final task = UrgentTask.newTask(4, 'Urgent', deadline);

      expect(task.deadline, equals(deadline));
    });

    test('restores urgent task from JSON', () {
      final json = {
        'type': 'urgent',
        'id': 5,
        'title': 'Restored urgent',
        'priority': 'high',
        'createdAt': DateTime(2026, 8, 12).toIso8601String(),
        'deadline': null,
        'isDone': true,
      };

      final task = UrgentTask.fromJson(json);

      expect(task.id, equals(5));
      expect(task.priority, equals(Priority.high));
      expect(task.isDone, isTrue);
    });
  });
}
