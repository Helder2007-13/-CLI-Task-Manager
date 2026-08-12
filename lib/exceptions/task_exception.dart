abstract class TaskException implements Exception {
  final String message;

  const TaskException(this.message);

  @override
  String toString() => message;
}

class TaskNotFoundException extends TaskException {
  final int taskId;

  const TaskNotFoundException(this.taskId)
    : super('Task with id $taskId not found.');
}

class InvalidInputException extends TaskException {
  const InvalidInputException(super.message);
}

class DuplicateTaskException extends TaskException {
  final int taskId;

  const DuplicateTaskException(this.taskId)
    : super('A task with id $taskId already exists.');
}

class StorageException extends TaskException {
  const StorageException(super.message);
}
