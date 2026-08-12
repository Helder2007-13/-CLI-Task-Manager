import 'package:task_manager/models/normal_task.dart';
import 'package:task_manager/models/priority.dart';
import 'package:task_manager/models/task.dart';
import 'package:task_manager/models/urgent_task.dart';
import 'package:task_manager/repositories/task_repository.dart';
import 'package:task_manager/storage/json_storage.dart';

class TaskService {
  final TaskRepository _repository;
  final JsonStorage _storage;

  int _nextId = 1;

  TaskService(this._repository, this._storage);

  void loadTasks() {
    final data = _storage.load();

    for (final json in data) {
      final task = _taskFromJson(json);

      try {
        _repository.add(task);
      } catch (_) {
        // Ignore duplicate IDs while loading.
        continue;
      }

      if (task.id >= _nextId) {
        _nextId = task.id + 1;
      }
    }
  }

  Task addTask(String title, Priority priority, [DateTime? deadline]) {
    final cleanTitle = title.trim();

    if (cleanTitle.isEmpty) {
      throw Exception('Task title cannot be empty.');
    }

    final task = NormalTask.newTask(_nextId++, cleanTitle, priority, deadline);

    _repository.add(task);
    _persist();

    return task;
  }

  Task addUrgentTask(String title, [DateTime? deadline]) {
    final cleanTitle = title.trim();

    if (cleanTitle.isEmpty) {
      throw Exception('Task title cannot be empty.');
    }

    final task = UrgentTask.newTask(_nextId++, cleanTitle, deadline);

    _repository.add(task);
    _persist();

    return task;
  }

  List<Task> getAllTasks() {
    return _repository.getAll();
  }

  List<Task> getTasksSortedByPriority() {
    final tasks = List<Task>.from(_repository.getAll());

    const order = {Priority.high: 0, Priority.medium: 1, Priority.low: 2};

    tasks.sort((a, b) => order[a.priority]!.compareTo(order[b.priority]!));

    return tasks;
  }

  List<Task> getTasksSortedByDate() {
    final tasks = List<Task>.from(_repository.getAll());

    tasks.sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return tasks;
  }

  void markAsDone(int id) {
    final task = _repository.search(id);

    task.isDone = true;

    _repository.update(task);

    _persist();
  }

  void deleteTask(int id) {
    _repository.delete(id);

    _persist();
  }

  void _persist() {
    final data = _repository.getAll().map((task) => task.toJson()).toList();

    _storage.save(data);
  }

  Task _taskFromJson(Map<String, dynamic> json) {
    final type = json['type'] as String? ?? 'normal';

    return switch (type) {
      'urgent' => UrgentTask.fromJson(json),
      'normal' => NormalTask.fromJson(json),
      _ => throw FormatException('Unknown task type: $type'),
    };
  }
}
