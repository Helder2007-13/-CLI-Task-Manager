import 'dart:io';

import 'package:test/test.dart';

import 'package:task_manager/exceptions/task_exception.dart';
import 'package:task_manager/models/normal_task.dart';
import 'package:task_manager/models/priority.dart';
import 'package:task_manager/models/urgent_task.dart';
import 'package:task_manager/repositories/task_repository.dart';
import 'package:task_manager/services/task_service.dart';
import 'package:task_manager/storage/json_storage.dart';

void main() {
  // ============================================================
  // TASK REPOSITORY TESTS
  // ============================================================

  group('TaskRepository', () {
    late TaskRepository repository;

    setUp(() {
      repository = TaskRepository();
    });

    test('add and retrieve a task', () {
      final task = NormalTask.newTask(1, 'Test task', Priority.medium);

      repository.add(task);

      final tasks = repository.getAll();

      expect(tasks.length, equals(1));
      expect(tasks.first.id, equals(1));
      expect(tasks.first.title, equals('Test task'));
      expect(tasks.first.priority, equals(Priority.medium));
    });

    test('delete a task', () {
      final task = NormalTask.newTask(1, 'Task to delete', Priority.low);

      repository.add(task);
      repository.delete(1);

      expect(repository.getAll(), isEmpty);
    });

    test('search an existing task by id', () {
      final task = NormalTask.newTask(1, 'Search task', Priority.medium);

      repository.add(task);

      final result = repository.search(1);

      expect(result.id, equals(1));
      expect(result.title, equals('Search task'));
    });

    test('search for a non-existent task throws TaskNotFoundException', () {
      expect(
        () => repository.search(999),
        throwsA(isA<TaskNotFoundException>()),
      );
    });

    test('update a task', () {
      final task = NormalTask.newTask(1, 'Old title', Priority.low);

      repository.add(task);

      task.title = 'New title';
      repository.update(task);

      final updated = repository.search(1);

      expect(updated.title, equals('New title'));
    });

    test('delete non-existent task throws TaskNotFoundException', () {
      expect(
        () => repository.delete(999),
        throwsA(isA<TaskNotFoundException>()),
      );
    });
  });

  // ============================================================
  // TASK SERVICE TESTS
  // ============================================================

  group('TaskService', () {
    late TaskService service;
    late String tempFilePath;

    setUp(() {
      tempFilePath = 'test_tasks_${DateTime.now().microsecondsSinceEpoch}.json';

      final repository = TaskRepository();
      final storage = JsonStorage(tempFilePath);

      service = TaskService(repository, storage);
    });

    tearDown(() {
      final file = File(tempFilePath);

      if (file.existsSync()) {
        file.deleteSync();
      }
    });

    test('add and list tasks', () {
      service.addTask('Task A', Priority.low);

      service.addUrgentTask('Task B');

      final tasks = service.getAllTasks();

      expect(tasks.length, equals(2));
      expect(tasks[0].title, equals('Task A'));
      expect(tasks[1].title, equals('Task B'));
      expect(tasks[1].priority, equals(Priority.high));
    });

    test('add task assigns automatic id', () {
      final task1 = service.addTask('First task', Priority.low);

      final task2 = service.addTask('Second task', Priority.medium);

      expect(task1.id, equals(1));
      expect(task2.id, equals(2));
    });

    test('add urgent task always uses high priority', () {
      final task = service.addUrgentTask('Urgent task');

      expect(task.type, equals('urgent'));
      expect(task.priority, equals(Priority.high));
      expect(task.isDone, isFalse);
    });

    test('mark a task as done', () {
      final task = service.addTask('Do homework', Priority.medium);

      expect(task.isDone, isFalse);

      service.markAsDone(task.id);

      final updated = service.getAllTasks().firstWhere((t) => t.id == task.id);

      expect(updated.isDone, isTrue);
    });

    test('marking a non-existent task throws TaskNotFoundException', () {
      expect(
        () => service.markAsDone(999),
        throwsA(isA<TaskNotFoundException>()),
      );
    });

    test('delete a task through service', () {
      final task = service.addTask('Temporary task', Priority.low);

      expect(service.getAllTasks().length, equals(1));

      service.deleteTask(task.id);

      expect(service.getAllTasks(), isEmpty);
    });

    test('delete non-existent task throws TaskNotFoundException', () {
      expect(
        () => service.deleteTask(999),
        throwsA(isA<TaskNotFoundException>()),
      );
    });

    test('sort tasks by priority', () {
      service.addTask('Low task', Priority.low);

      service.addTask('High task', Priority.high);

      service.addTask('Medium task', Priority.medium);

      final tasks = service.getTasksSortedByPriority();

      expect(tasks.length, equals(3));
      expect(tasks[0].priority, equals(Priority.high));
      expect(tasks[1].priority, equals(Priority.medium));
      expect(tasks[2].priority, equals(Priority.low));
    });

    test('sort tasks by creation date', () {
      service.addTask('First task', Priority.low);

      service.addTask('Second task', Priority.medium);

      final tasks = service.getTasksSortedByDate();

      expect(tasks.length, equals(2));
      expect(tasks.first.title, equals('Second task'));
    });
  });

  // ============================================================
  // JSON SERIALIZATION TESTS
  // ============================================================

  group('JSON serialization', () {
    test('NormalTask converts correctly to JSON', () {
      final deadline = DateTime(2026, 12, 31);

      final task = NormalTask.newTask(
        1,
        'Normal task',
        Priority.medium,
        deadline,
      );

      final json = task.toJson();

      expect(json['type'], equals('normal'));
      expect(json['id'], equals(1));
      expect(json['title'], equals('Normal task'));
      expect(json['priority'], equals('medium'));
      expect(json['createdAt'], isNotNull);
      expect(json['deadline'], equals(deadline.toIso8601String()));
      expect(json['isDone'], isFalse);
    });

    test('UrgentTask converts correctly to JSON', () {
      final deadline = DateTime(2026, 12, 31);

      final task = UrgentTask.newTask(2, 'Urgent task', deadline);

      final json = task.toJson();

      expect(json['type'], equals('urgent'));
      expect(json['id'], equals(2));
      expect(json['title'], equals('Urgent task'));
      expect(json['priority'], equals('high'));
      expect(json['deadline'], equals(deadline.toIso8601String()));
      expect(json['isDone'], isFalse);
    });

    test('NormalTask survives JSON round-trip', () {
      final deadline = DateTime(2026, 12, 31);

      final original = NormalTask.newTask(
        1,
        'Normal task',
        Priority.medium,
        deadline,
      );

      final json = original.toJson();
      final restored = NormalTask.fromJson(json);

      expect(restored.id, equals(original.id));
      expect(restored.title, equals(original.title));
      expect(restored.priority, equals(original.priority));
      expect(restored.deadline, equals(original.deadline));
      expect(restored.isDone, equals(original.isDone));
      expect(restored.type, equals('normal'));
    });

    test('UrgentTask survives JSON round-trip', () {
      final deadline = DateTime(2026, 12, 31);

      final original = UrgentTask.newTask(2, 'Urgent task', deadline);

      final json = original.toJson();
      final restored = UrgentTask.fromJson(json);

      expect(restored.id, equals(original.id));
      expect(restored.title, equals(original.title));
      expect(restored.priority, equals(Priority.high));
      expect(restored.deadline, equals(original.deadline));
      expect(restored.isDone, equals(original.isDone));
      expect(restored.type, equals('urgent'));
    });

    test('NormalTask preserves high priority after JSON round-trip', () {
      final original = NormalTask.newTask(
        10,
        'High priority task',
        Priority.high,
      );

      final json = original.toJson();
      final restored = NormalTask.fromJson(json);

      expect(restored.priority, equals(Priority.high));
    });
  });

  // ============================================================
  // JSON STORAGE TESTS
  // ============================================================

  group('JsonStorage', () {
    late String filePath;
    late JsonStorage storage;

    setUp(() {
      filePath = 'storage_test_${DateTime.now().microsecondsSinceEpoch}.json';

      storage = JsonStorage(filePath);
    });

    tearDown(() {
      final file = File(filePath);

      if (file.existsSync()) {
        file.deleteSync();
      }
    });

    test('load returns empty list when file does not exist', () {
      final result = storage.load();

      expect(result, isEmpty);
    });

    test('save and load JSON data', () {
      final data = [
        {
          'type': 'normal',
          'id': 1,
          'title': 'Test task',
          'priority': 'medium',
          'createdAt': DateTime(2026, 8, 11).toIso8601String(),
          'deadline': null,
          'isDone': false,
        },
      ];

      storage.save(data);

      final result = storage.load();

      expect(result.length, equals(1));
      expect(result.first['id'], equals(1));
      expect(result.first['title'], equals('Test task'));
      expect(result.first['priority'], equals('medium'));
      expect(result.first['isDone'], equals(false));
    });
  });
}
