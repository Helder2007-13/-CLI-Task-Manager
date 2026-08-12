# Task Manager CLI

A complete command-line task management application written in pure Dart.

## Features

- Add normal tasks
- Add urgent tasks
- Set priority:
  - low
  - medium
  - high
- Add optional deadlines
- List all tasks
- Sort tasks by priority
- Sort tasks by creation date
- Mark tasks as completed
- Delete tasks
- Save tasks to a local JSON file
- Load tasks automatically when the application starts
- Custom exception handling
- Generic repository
- Abstract classes and inheritance
- Unit tests

## Technologies

- Dart 3.12.2+
- Dart `dart:io`
- JSON
- Package `test`

No Flutter is required.

## Project Structure

```text
lib/
├── cli/
│   ├── input_handler.dart
│   └── menu.dart
├── exceptions/
│   └── task_exception.dart
├── interfaces/
│   └── repository.dart
├── models/
│   ├── priority.dart
│   ├── task.dart
│   ├── normal_task.dart
│   └── urgent_task.dart
├── repositories/
│   └── task_repository.dart
├── services/
│   └── task_service.dart
└── storage/
    └── json_storage.dart

test/
├── models/
│   ├── normal_task_test.dart
│   └── urgent_task_test.dart
├── repositories/
│   └── task_repository_test.dart
├── services/
│   └── task_service_test.dart
└── storage/
    └── json_storage_test.dart

bin/
└── task_manager.dart