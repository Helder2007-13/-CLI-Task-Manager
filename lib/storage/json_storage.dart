import 'dart:convert';
import 'dart:io';

import 'package:task_manager/exceptions/task_exception.dart';

class JsonStorage {
  final String filePath;

  const JsonStorage([this.filePath = 'tasks.json']);

  void save(List<Map<String, dynamic>> tasks) {
    try {
      final file = File(filePath);
      final jsonString = const JsonEncoder.withIndent('  ').convert(tasks);

      file.writeAsStringSync(jsonString);
    } catch (e) {
      throw StorageException('Failed to save tasks: $e');
    }
  }

  List<Map<String, dynamic>> load() {
    try {
      final file = File(filePath);

      if (!file.existsSync()) {
        return [];
      }

      final content = file.readAsStringSync();

      if (content.trim().isEmpty) {
        return [];
      }

      final decoded = jsonDecode(content);

      if (decoded is! List) {
        throw const FormatException('JSON root must be a list.');
      }

      return decoded
          .map<Map<String, dynamic>>(
            (item) => Map<String, dynamic>.from(item as Map),
          )
          .toList();
    } catch (e) {
      if (e is StorageException) {
        rethrow;
      }

      throw StorageException('Failed to load tasks: $e');
    }
  }
}
