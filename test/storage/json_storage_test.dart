import 'dart:io';

import 'package:test/test.dart';

import 'package:task_manager/storage/json_storage.dart';

void main() {
  group('JsonStorage', () {
    late String filePath;
    late JsonStorage storage;

    setUp(() {
      filePath = 'storage_test_${DateTime.now().microsecondsSinceEpoch}.json';

      storage = JsonStorage(filePath);
    });

    tearDown(() {
      final file = File(filePath);

      if (file.existsSync()) {
        file.deleteSync();
      }
    });

    test('returns empty list when file does not exist', () {
      final result = storage.load();

      expect(result, isEmpty);
    });

    test('saves tasks to file', () {
      final tasks = [
        {'id': 1, 'title': 'Test', 'priority': 'high', 'isDone': false},
      ];

      storage.save(tasks);

      expect(File(filePath).existsSync(), isTrue);
    });

    test('loads saved tasks', () {
      final tasks = [
        {'id': 1, 'title': 'Test', 'priority': 'high', 'isDone': false},
      ];

      storage.save(tasks);

      final result = storage.load();

      expect(result.length, equals(1));

      expect(result.first['title'], equals('Test'));

      expect(result.first['priority'], equals('high'));
    });

    test('returns empty list for empty file', () {
      File(filePath).writeAsStringSync('');

      final result = storage.load();

      expect(result, isEmpty);
    });

    test('preserves multiple tasks', () {
      final tasks = [
        {'id': 1, 'title': 'First', 'priority': 'low', 'isDone': false},
        {'id': 2, 'title': 'Second', 'priority': 'high', 'isDone': true},
      ];

      storage.save(tasks);

      final result = storage.load();

      expect(result.length, equals(2));

      expect(result[0]['title'], equals('First'));

      expect(result[1]['title'], equals('Second'));

      expect(result[1]['isDone'], equals(true));
    });
  });
}
