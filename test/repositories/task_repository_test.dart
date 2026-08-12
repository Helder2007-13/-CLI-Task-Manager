import 'package:test/test.dart';

import 'package:task_manager/exceptions/task_exception.dart';
import 'package:task_manager/models/normal_task.dart';
import 'package:task_manager/models/priority.dart';
import 'package:task_manager/repositories/task_repository.dart';

void main() {
  group('TaskRepository', () {
    late TaskRepository repository;

    setUp(() {
      repository = TaskRepository();
    });

    test('adds a task', () {
      final task = NormalTask.newTask(1, 'Learn Dart', Priority.high);

      repository.add(task);

      expect(repository.getAll().length, equals(1));
    });

    test('searches an existing task', () {
      final task = NormalTask.newTask(1, 'Learn Dart', Priority.medium);

      repository.add(task);

      final result = repository.search(1);

      expect(result.title, equals('Learn Dart'));
    });

    test('throws TaskNotFoundException when searching unknown id', () {
      expect(
        () => repository.search(999),
        throwsA(isA<TaskNotFoundException>()),
      );
    });

    test('deletes a task', () {
      final task = NormalTask.newTask(1, 'Delete', Priority.low);

      repository.add(task);
      repository.delete(1);

      expect(repository.getAll(), isEmpty);
    });

    test('throws when deleting unknown task', () {
      expect(
        () => repository.delete(999),
        throwsA(isA<TaskNotFoundException>()),
      );
    });

    test('updates a task', () {
      final task = NormalTask.newTask(1, 'Old title', Priority.low);

      repository.add(task);

      task.title = 'New title';

      repository.update(task);

      expect(repository.search(1).title, equals('New title'));
    });

    test('throws when updating unknown task', () {
      final task = NormalTask.newTask(999, 'Unknown', Priority.low);

      expect(
        () => repository.update(task),
        throwsA(isA<TaskNotFoundException>()),
      );
    });

    test('throws when adding duplicate id', () {
      final task1 = NormalTask.newTask(1, 'First', Priority.low);

      final task2 = NormalTask.newTask(1, 'Second', Priority.high);

      repository.add(task1);

      expect(
        () => repository.add(task2),
        throwsA(isA<DuplicateTaskException>()),
      );
    });
  });
}
