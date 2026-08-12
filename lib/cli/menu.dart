import 'package:task_manager/cli/input_handler.dart';
import 'package:task_manager/exceptions/task_exception.dart';
import 'package:task_manager/models/task.dart';
import 'package:task_manager/services/task_service.dart';

class Menu {
  final TaskService _service;
  final InputHandler _input;

  Menu(this._service, this._input);

  void run() {
    print('');
    print('========================================');
    print('       TASK MANAGER CLI');
    print('========================================');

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
      } on FormatException catch (e) {
        print('Invalid data: ${e.message}');
      } catch (e) {
        print('Unexpected error: $e');
      }
    }
  }

  void _printMenu() {
    print('\n------------- MENU -------------');
    print('1. Add a task');
    print('2. List tasks');
    print('3. Mark a task as done');
    print('4. Delete a task');
    print('5. Exit');
    print('--------------------------------');
  }

  void _addTask() {
    print('\n--- ADD TASK ---');

    final title = _input.readString('Title: ');

    print('\nTask type:');
    print('1. Normal');
    print('2. Urgent');

    final type = _input.readInt('Choose type (1-2): ');

    if (type == 2) {
      final deadline = _input.readOptionalDeadline();

      final task = _service.addUrgentTask(title, deadline);

      print('Urgent task #${task.id} added successfully.');

      return;
    }

    if (type != 1) {
      throw const InvalidInputException('Task type must be 1 or 2.');
    }

    final priority = _input.readPriority();

    final deadline = _input.readOptionalDeadline();

    final task = _service.addTask(title, priority, deadline);

    print('Task #${task.id} added successfully.');
  }

  void _listTasks() {
    final tasks = _service.getAllTasks();

    if (tasks.isEmpty) {
      print('\nNo tasks available.');
      return;
    }

    print('\nSort by:');
    print('1. Priority (high -> low)');
    print('2. Creation date (newest first)');
    print('3. Original order');

    final choice = _input.readInt('Choose (1-3): ');

    final sorted = switch (choice) {
      1 => _service.getTasksSortedByPriority(),
      2 => _service.getTasksSortedByDate(),
      3 => _service.getAllTasks(),
      _ => throw const InvalidInputException('Sort option must be 1, 2, or 3.'),
    };

    _printTaskTable(sorted);
  }

  void _printTaskTable(List<Task> tasks) {
    print('');
    print(
      '${'ID'.padRight(5)}'
      '${'Status'.padRight(10)}'
      '${'Priority'.padRight(10)}'
      '${'Type'.padRight(10)}'
      '${'Deadline'.padRight(14)}'
      'Title',
    );

    print('-' * 75);

    for (final task in tasks) {
      final status = task.isDone ? '[DONE]' : '[TODO]';

      final priority = task.priority.name.toUpperCase();

      final deadline = task.deadline == null
          ? '-'
          : _formatDate(task.deadline!);

      print(
        '${task.id.toString().padRight(5)}'
        '${status.padRight(10)}'
        '${priority.padRight(10)}'
        '${task.type.padRight(10)}'
        '${deadline.padRight(14)}'
        '${task.title}',
      );
    }
  }

  String _formatDate(DateTime date) {
    return '${date.year}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
  }

  void _markAsDone() {
    print('\n--- MARK TASK AS DONE ---');

    final id = _input.readInt('Task ID: ');

    _service.markAsDone(id);

    print('Task #$id marked as done.');
  }

  void _deleteTask() {
    print('\n--- DELETE TASK ---');

    final id = _input.readInt('Task ID: ');

    _service.deleteTask(id);

    print('Task #$id deleted.');
  }
}
