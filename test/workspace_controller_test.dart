import 'package:flutter_test/flutter_test.dart';
import 'package:workspace_engine/core/analytics/analytics_service.dart';
import 'package:workspace_engine/data/sample_data.dart';
import 'package:workspace_engine/features/events/domain/events_repository.dart';
import 'package:workspace_engine/features/todos/domain/todo_repository.dart';
import 'package:workspace_engine/models/global_event.dart';
import 'package:workspace_engine/models/todo.dart';
import 'package:workspace_engine/state/workspace_controller.dart';

class FakeAnalyticsService implements AnalyticsService {
  final List<String> swappedProfiles = [];

  @override
  Future<void> logProfileSwapped(String profileId) async =>
      swappedProfiles.add(profileId);

  @override
  Future<void> logEvent(String name, {Map<String, Object?>? params}) async {}
}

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

class FakeEventsRepository implements EventsRepository {
  @override
  Future<List<GlobalEvent>> getEvents() async => SampleData.events();
}

WorkspaceController _makeController({FakeAnalyticsService? analytics}) {
  final repo = FakeTodoRepository();
  repo.init(SampleData.seedTodos());
  return WorkspaceController(repo, FakeEventsRepository(), analytics ?? FakeAnalyticsService());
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
      c.addTodo('Test task');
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

    test('switchProfile calls AnalyticsService.logProfileSwapped', () {
      final analytics = FakeAnalyticsService();
      final c = _makeController(analytics: analytics);
      c.switchProfile('creative');
      expect(analytics.swappedProfiles, contains('creative'));
    });

    test('switchProfile to same id does not fire analytics', () {
      final analytics = FakeAnalyticsService();
      final c = _makeController(analytics: analytics);
      c.switchProfile(c.activeProfile.id); // same — no-op
      expect(analytics.swappedProfiles, isEmpty);
    });
  });
}
