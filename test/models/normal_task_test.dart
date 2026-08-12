import 'package:test/test.dart';

import 'package:task_manager/models/normal_task.dart';
import 'package:task_manager/models/priority.dart';

void main() {
  group('NormalTask', () {
    test('creates a normal task', () {
      final task = NormalTask.newTask(1, 'Study Dart', Priority.medium);

      expect(task.id, equals(1));
      expect(task.title, equals('Study Dart'));
      expect(task.priority, equals(Priority.medium));
      expect(task.isDone, isFalse);
      expect(task.type, equals('normal'));
    });

    test('supports deadline', () {
      final deadline = DateTime(2026, 12, 31);

      final task = NormalTask.newTask(1, 'Project', Priority.high, deadline);

      expect(task.deadline, equals(deadline));
    });

    test('serializes to JSON', () {
      final task = NormalTask.newTask(1, 'JSON test', Priority.low);

      final json = task.toJson();

      expect(json['type'], equals('normal'));
      expect(json['id'], equals(1));
      expect(json['title'], equals('JSON test'));
      expect(json['priority'], equals('low'));
      expect(json['isDone'], isFalse);
    });

    test('restores from JSON', () {
      final json = {
        'type': 'normal',
        'id': 10,
        'title': 'Restored',
        'priority': 'medium',
        'createdAt': DateTime(2026, 8, 12).toIso8601String(),
        'deadline': null,
        'isDone': false,
      };

      final task = NormalTask.fromJson(json);

      expect(task.id, equals(10));
      expect(task.title, equals('Restored'));
      expect(task.priority, equals(Priority.medium));
      expect(task.isDone, isFalse);
    });

    test('restores high priority correctly', () {
      final json = {
        'type': 'normal',
        'id': 11,
        'title': 'High',
        'priority': 'high',
        'createdAt': DateTime(2026, 8, 12).toIso8601String(),
        'deadline': null,
        'isDone': false,
      };

      final task = NormalTask.fromJson(json);

      expect(task.priority, equals(Priority.high));
    });
  });
}
