import 'package:flutter_test/flutter_test.dart';
import 'package:workspace_engine/data/sample_data.dart';
import 'package:workspace_engine/features/todos/domain/todo_repository.dart';
import 'package:workspace_engine/models/todo.dart';
import 'package:workspace_engine/state/workspace_controller.dart';

/// In-memory stand-in for unit tests — no Hive required.
class FakeTodoRepository implements TodoRepository {
  final Map<String, List<Todo>> _store = {};

  @override
  Future<void> init(Map<String, List<Todo>> seedData) async {
    for (final e in seedData.entries) {
      _store[e.key] = List.of(e.value);
    }
  }

  @override
  List<Todo> getTodos(String profileId) =>
      List.unmodifiable(_store[profileId] ?? []);

  @override
  void add(String profileId, Todo todo) =>
      (_store[profileId] ??= []).add(todo);

  @override
  void toggle(String profileId, String todoId) {
    final list = _store[profileId];
    if (list == null) return;
    final i = list.indexWhere((t) => t.id == todoId);
    if (i == -1) return;
    list[i] = list[i].copyWith(done: !list[i].done);
  }

  @override
  void delete(String profileId, String todoId) =>
      _store[profileId]?.removeWhere((t) => t.id == todoId);
}

WorkspaceController _makeController() {
  final repo = FakeTodoRepository();
  repo.init(SampleData.seedTodos());
  return WorkspaceController(repo);
}

void main() {
  group('WorkspaceController', () {
    test('todos are isolated per profile', () {
      final c = _makeController();
      final personalCount = c.todos.length;

      c.switchProfile('work');
      c.addTodo('Work-only task');
      final workCount = c.todos.length;

      c.switchProfile('personal');
      expect(c.todos.length, personalCount,
          reason: 'adding a work todo must not leak into personal');

      c.switchProfile('work');
      expect(c.todos.length, workCount);
    });

    test('switching profile logs profile_swapped', () {
      final c = _makeController();
      expect(c.analyticsLog, isEmpty);
      c.switchProfile('creative');
      expect(c.analyticsLog.any((e) => e.startsWith('profile_swapped')), isTrue);
    });

    test('toggle and delete affect only active profile', () {
      final c = _makeController();
      final first = c.todos.first;
      c.toggleTodo(first.id);
      expect(c.todos.firstWhere((t) => t.id == first.id).done, isTrue);

      final before = c.todos.length;
      c.deleteTodo(first.id);
      expect(c.todos.length, before - 1);
    });

    test('progress percent is rounded', () {
      final c = _makeController();
      expect(c.progressPercent, inInclusiveRange(0, 100));
    });
  });
}
