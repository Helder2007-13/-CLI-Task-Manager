import 'package:task_manager/exceptions/task_exception.dart';
import 'package:task_manager/interfaces/repository.dart';
import 'package:task_manager/models/task.dart';

class TaskRepository implements Repository<Task> {
  final List<Task> _tasks = [];

  @override
  void add(Task task) {
    _tasks.add(task);
  }

  @override
  void delete(int id) {
    final index = _tasks.indexWhere((task) => task.id == id);

    if (index == -1) {
      throw TaskNotFoundException(id);
    }

    _tasks.removeAt(index);
  }

  @override
  void update(Task task) {
    final index = _tasks.indexWhere(
      (existingTask) => existingTask.id == task.id,
    );

    if (index == -1) {
      throw TaskNotFoundException(task.id);
    }

    _tasks[index] = task;
  }

  @override
  Task search(int id) {
    final index = _tasks.indexWhere((task) => task.id == id);

    if (index == -1) {
      throw TaskNotFoundException(id);
    }

    return _tasks[index];
  }

  @override
  List<Task> getAll() {
    return List<Task>.from(_tasks);
  }

  void clear() {
    _tasks.clear();
  }
}
