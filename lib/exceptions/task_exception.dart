abstract class TaskException implements Exception {
  final String message;

  const TaskException(this.message);

  @override
  String toString() => message;
}

class TaskNotFoundException extends TaskException {
  final int taskId;

  const TaskNotFoundException(this.taskId)
    : super('Task with id $taskId was not found.');
}

class InvalidInputException extends TaskException {
  const InvalidInputException(super.message);
}

class StorageException extends TaskException {
  const StorageException(super.message);
}
