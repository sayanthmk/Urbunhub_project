import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:workspace_engine/features/todos/data/dto/todo_dto.dart';
import 'package:workspace_engine/features/todos/data/hive_todo_repository.dart';
import 'package:workspace_engine/models/todo.dart';

void main() {
  late HiveTodoRepository repo;
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('hive_test_');
    Hive.init(tempDir.path);
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(TodoDtoAdapter());
    }
    repo = HiveTodoRepository();
  });

  tearDown(() async {
    await Hive.close();
    await tempDir.delete(recursive: true);
  });

  group('HiveTodoRepository', () {
    const profileA = 'personal';
    const profileB = 'work';

    final seedA = [
      const Todo(id: 'a1', text: 'Task A1'),
      const Todo(id: 'a2', text: 'Task A2'),
    ];
    final seedB = [
      const Todo(id: 'b1', text: 'Task B1'),
    ];

    test('init seeds boxes and getTodos returns them', () async {
      await repo.init({profileA: seedA, profileB: seedB});

      expect(repo.getTodos(profileA).map((t) => t.id), containsAll(['a1', 'a2']));
      expect(repo.getTodos(profileB).map((t) => t.id), contains('b1'));
    });

    test('init does not overwrite existing data on second call', () async {
      await repo.init({profileA: seedA});
      repo.add(profileA, const Todo(id: 'extra', text: 'Extra'));

      await repo.init({profileA: seedA}); // second call must be a no-op
      expect(repo.getTodos(profileA).length, 3,
          reason: 'box was not empty so seed must be skipped');
    });

    test('add persists a todo', () async {
      await repo.init({profileA: []});
      repo.add(profileA, const Todo(id: 'new1', text: 'New'));
      expect(repo.getTodos(profileA).any((t) => t.id == 'new1'), isTrue);
    });

    test('toggle flips done state', () async {
      await repo.init({profileA: seedA});
      expect(repo.getTodos(profileA).first.done, isFalse);

      repo.toggle(profileA, 'a1');
      expect(repo.getTodos(profileA).firstWhere((t) => t.id == 'a1').done, isTrue);

      repo.toggle(profileA, 'a1');
      expect(repo.getTodos(profileA).firstWhere((t) => t.id == 'a1').done, isFalse);
    });

    test('delete removes a todo', () async {
      await repo.init({profileA: seedA});
      repo.delete(profileA, 'a1');
      expect(repo.getTodos(profileA).any((t) => t.id == 'a1'), isFalse);
      expect(repo.getTodos(profileA).length, 1);
    });

    test('profile boxes are isolated — changes in A do not affect B', () async {
      await repo.init({profileA: seedA, profileB: seedB});
      repo.add(profileA, const Todo(id: 'leak', text: 'Should not leak'));
      repo.delete(profileA, 'a1');
      repo.toggle(profileA, 'a2');

      // Profile B must be unchanged
      final bTodos = repo.getTodos(profileB);
      expect(bTodos.length, 1);
      expect(bTodos.first.id, 'b1');
      expect(bTodos.first.done, isFalse);
    });
  });
}
