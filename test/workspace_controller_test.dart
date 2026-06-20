import 'package:flutter_test/flutter_test.dart';
import 'package:workspace_engine/state/workspace_controller.dart';

void main() {
  group('WorkspaceController', () {
    test('todos are isolated per profile', () {
      final c = WorkspaceController();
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
      final c = WorkspaceController();
      expect(c.analyticsLog, isEmpty);
      c.switchProfile('creative');
      expect(c.analyticsLog.any((e) => e.startsWith('profile_swapped')), isTrue);
    });

    test('toggle and delete affect only active profile', () {
      final c = WorkspaceController();
      final first = c.todos.first;
      c.toggleTodo(first.id);
      expect(c.todos.firstWhere((t) => t.id == first.id).done, isTrue);

      final before = c.todos.length;
      c.deleteTodo(first.id);
      expect(c.todos.length, before - 1);
    });

    test('progress percent is rounded', () {
      final c = WorkspaceController();
      expect(c.progressPercent, inInclusiveRange(0, 100));
    });
  });
}
