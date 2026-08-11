import 'package:task_manager/cli/input_handler.dart';
import 'package:task_manager/exceptions/task_exception.dart';
import 'package:task_manager/models/task.dart';
import 'package:task_manager/services/task_service.dart';

class Menu {
  final TaskService _service;
  final InputHandler _input;

  Menu(this._service, this._input);

  void run() {
    print('\n========================================');
    print('          TASK MANAGER CLI');
    print('========================================\n');

    var running = true;

    while (running) {
      _printMenu();

      try {
        final choice = _input.readInt('\nYour choice: ');

        switch (choice) {
          case 1:
            _addTask();

          case 2:
            _listTasks();

          case 3:
            _markAsDone();

          case 4:
            _deleteTask();

          case 5:
            running = false;
            print('\nGoodbye!');

          default:
            print('Please choose a number between 1 and 5.');
        }
      } on TaskException catch (e) {
        print('Error: ${e.message}');
      }
    }
  }

  void _printMenu() {
    print('\n--- Menu ---');
    print('  1. Add a task');
    print('  2. List tasks');
    print('  3. Mark a task as done');
    print('  4. Delete a task');
    print('  5. Exit');
  }

  void _addTask() {
    print('\n--- Add a new task ---');

    final title = _input.readString('  Title: ');

    print('\n  Task type:');
    print('  1. Normal');
    print('  2. Urgent');

    final typeChoice = _input.readInt('  Choose type (1-2): ');

    if (typeChoice != 1 && typeChoice != 2) {
      throw const InvalidInputException('Task type must be 1 or 2.');
    }

    final deadline = _input.readOptionalDeadline();

    if (typeChoice == 2) {
      final task = _service.addUrgentTask(title, deadline);

      print('Task #${task.id} added successfully.');
    } else {
      final priority = _input.readPriority();

      final task = _service.addTask(title, priority, deadline);

      print('Task #${task.id} added successfully.');
    }
  }

  void _listTasks() {
    final tasks = _service.getAllTasks();

    if (tasks.isEmpty) {
      print('\nNo tasks yet.');
      return;
    }

    print('\nSort by:');
    print('  1. Priority (high -> low)');
    print('  2. Date (newest first)');
    print('  3. No sort');

    final choice = _input.readInt('  Choose (1-3): ');

    final sorted = switch (choice) {
      1 => _service.getTasksSortedByPriority(),
      2 => _service.getTasksSortedByDate(),
      3 => _service.getAllTasks(),
      _ => throw const InvalidInputException('Sort choice must be 1, 2, or 3.'),
    };

    print('');

    _printTaskTable(sorted);
  }

  void _printTaskTable(List<Task> tasks) {
    print(
      '${'ID'.padRight(5)}'
      '${'Status'.padRight(9)}'
      '${'Priority'.padRight(10)}'
      '${'Type'.padRight(9)}'
      '${'Deadline'.padRight(14)}'
      'Title',
    );

    print('-' * 70);

    for (final task in tasks) {
      final status = task.isDone ? '[X]' : '[ ]';

      final priority = task.priority.name.toUpperCase();

      final type = task.type;

      final deadline = task.deadline != null
          ? '${task.deadline!.year}-'
                '${task.deadline!.month.toString().padLeft(2, '0')}-'
                '${task.deadline!.day.toString().padLeft(2, '0')}'
          : '-';

      print(
        '${task.id.toString().padRight(5)}'
        '${status.padRight(9)}'
        '${priority.padRight(10)}'
        '${type.padRight(9)}'
        '${deadline.padRight(14)}'
        '${task.title}',
      );
    }
  }

  void _markAsDone() {
    print('\n--- Mark a task as done ---');

    final id = _input.readInt('  Task ID: ');

    _service.markAsDone(id);

    print('Task #$id marked as done.');
  }

  void _deleteTask() {
    print('\n--- Delete a task ---');

    final id = _input.readInt('  Task ID: ');

    _service.deleteTask(id);

    print('Task #$id deleted.');
  }
}
