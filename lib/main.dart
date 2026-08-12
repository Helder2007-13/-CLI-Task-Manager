import 'package:task_manager/cli/input_handler.dart';
import 'package:task_manager/cli/menu.dart';
import 'package:task_manager/repositories/task_repository.dart';
import 'package:task_manager/services/task_service.dart';
import 'package:task_manager/storage/json_storage.dart';

void main() {
  final repository = TaskRepository();
  final storage = JsonStorage();
  final service = TaskService(repository, storage);
  final input = InputHandler();

  service.loadTasks();

  final menu = Menu(service, input);
  menu.run();
}
