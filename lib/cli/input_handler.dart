import 'dart:io';

import 'package:task_manager/exceptions/task_exception.dart';
import 'package:task_manager/models/priority.dart';

class InputHandler {
  String readString(String prompt) {
    stdout.write(prompt);

    final input = stdin.readLineSync()?.trim() ?? '';

    if (input.isEmpty) {
      throw const InvalidInputException('Input cannot be empty.');
    }

    return input;
  }

  int readInt(String prompt) {
    stdout.write(prompt);

    final input = stdin.readLineSync()?.trim() ?? '';

    final value = int.tryParse(input);

    if (value == null) {
      throw InvalidInputException('"$input" is not a valid number.');
    }

    return value;
  }

  Priority readPriority() {
    stdout.writeln();
    stdout.writeln('1. Low');
    stdout.writeln('2. Medium');
    stdout.writeln('3. High');

    final choice = readInt('Choose priority (1-3): ');

    return switch (choice) {
      1 => Priority.low,
      2 => Priority.medium,
      3 => Priority.high,
      _ => throw const InvalidInputException('Priority must be 1, 2, or 3.'),
    };
  }

  DateTime? readOptionalDeadline() {
    stdout.write('Deadline (YYYY-MM-DD, or Enter to skip): ');

    final input = stdin.readLineSync()?.trim() ?? '';

    if (input.isEmpty) {
      return null;
    }

    final date = DateTime.tryParse(input);

    if (date == null) {
      throw InvalidInputException('"$input" is not a valid date.');
    }

    return date;
  }
}
