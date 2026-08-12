import 'dart:io';

import 'package:test/test.dart';

import 'package:task_manager/exceptions/task_exception.dart';
import 'package:task_manager/models/priority.dart';
import 'package:task_manager/repositories/task_repository.dart';
import 'package:task_manager/services/task_service.dart';
import 'package:task_manager/storage/json_storage.dart';

void main() {
  group('TaskService', () {
    late TaskService service;
    late String filePath;

    setUp(() {
      filePath = 'test_tasks_${DateTime.now().microsecondsSinceEpoch}.json';

      service = TaskService(TaskRepository(), JsonStorage(filePath));
    });

    tearDown(() {
      final file = File(filePath);

      if (file.existsSync()) {
        file.deleteSync();
      }
    });

    test('adds normal task', () {
      final task = service.addTask('Learn Dart', Priority.medium);

      expect(task.id, equals(1));
      expect(task.title, equals('Learn Dart'));
      expect(task.priority, equals(Priority.medium));
    });

    test('adds urgent task', () {
      final task = service.addUrgentTask('Critical task');

      expect(task.priority, equals(Priority.high));
      expect(task.type, equals('urgent'));
    });

    test('marks task as done', () {
      final task = service.addTask('Homework', Priority.low);

      service.markAsDone(task.id);

      expect(service.getAllTasks().first.isDone, isTrue);
    });

    test('throws when marking unknown task as done', () {
      expect(
        () => service.markAsDone(999),
        throwsA(isA<TaskNotFoundException>()),
      );
    });

    test('deletes task', () {
      final task = service.addTask('Temporary', Priority.low);

      service.deleteTask(task.id);

      expect(service.getAllTasks(), isEmpty);
    });

    test('throws when deleting unknown task', () {
      expect(
        () => service.deleteTask(999),
        throwsA(isA<TaskNotFoundException>()),
      );
    });

    test('sorts by priority', () {
      service.addTask('Low', Priority.low);

      service.addTask('High', Priority.high);

      service.addTask('Medium', Priority.medium);

      final tasks = service.getTasksSortedByPriority();

      expect(tasks[0].priority, equals(Priority.high));

      expect(tasks[1].priority, equals(Priority.medium));

      expect(tasks[2].priority, equals(Priority.low));
    });

    test('sorts by creation date', () async {
      final first = service.addTask('First', Priority.low);

      await Future<void>.delayed(const Duration(milliseconds: 2));

      final second = service.addTask('Second', Priority.high);

      final tasks = service.getTasksSortedByDate();

      expect(tasks.length, equals(2));

      expect(tasks.first.id, equals(second.id));

      expect(tasks.last.id, equals(first.id));
    });

    test('persists tasks to JSON', () {
      service.addTask('Persistent task', Priority.high);

      final file = File(filePath);

      expect(file.existsSync(), isTrue);
    });

    test('loads tasks from JSON', () {
      service.addTask('Saved task', Priority.medium);

      final newRepository = TaskRepository();

      final newService = TaskService(newRepository, JsonStorage(filePath));

      newService.loadTasks();

      final tasks = newService.getAllTasks();

      expect(tasks.length, equals(1));

      expect(tasks.first.title, equals('Saved task'));
    });
  });
}
