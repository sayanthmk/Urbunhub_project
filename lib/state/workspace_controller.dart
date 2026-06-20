import 'package:flutter/foundation.dart';

import '../data/sample_data.dart';
import '../models/global_event.dart';
import '../models/todo.dart';
import '../models/workspace_profile.dart';

/// Single source of truth for the demo. In production these responsibilities
/// would split across repositories (Hive-backed todos, Retrofit events) behind
/// get_it/injectable. Here it stays in-memory for the visual demo.
class WorkspaceController extends ChangeNotifier {
  WorkspaceController() {
    _todosByProfile = SampleData.seedTodos();
    _events = SampleData.events();
  }

  final List<WorkspaceProfile> profiles = SampleData.profiles;
  late Map<String, List<Todo>> _todosByProfile;
  late List<GlobalEvent> _events;

  String _activeProfileId = SampleData.profiles.first.id;
  int _todoCounter = 0;

  /// Simulated analytics sink. Each profile switch logs `profile_swapped`.
  final List<String> analyticsLog = [];

  WorkspaceProfile get activeProfile =>
      profiles.firstWhere((p) => p.id == _activeProfileId);

  List<GlobalEvent> get events => List.unmodifiable(_events);

  List<Todo> get todos =>
      List.unmodifiable(_todosByProfile[_activeProfileId] ?? const []);

  int get doneCount => todos.where((t) => t.done).length;

  int get progressPercent =>
      todos.isEmpty ? 0 : ((doneCount / todos.length) * 100).round();

  GlobalEvent eventById(int id) => _events.firstWhere((e) => e.id == id);

  void switchProfile(String id) {
    if (id == _activeProfileId) return;
    _activeProfileId = id;
    _logEvent('profile_swapped', {'profile': id});
    notifyListeners();
  }

  void addTodo(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    final list = _todosByProfile.putIfAbsent(_activeProfileId, () => []);
    list.add(Todo(id: 'n${_todoCounter++}', text: trimmed));
    notifyListeners();
  }

  void toggleTodo(String id) {
    final list = _todosByProfile[_activeProfileId];
    if (list == null) return;
    final i = list.indexWhere((t) => t.id == id);
    if (i == -1) return;
    list[i] = list[i].copyWith(done: !list[i].done);
    notifyListeners();
  }

  void deleteTodo(String id) {
    _todosByProfile[_activeProfileId]?.removeWhere((t) => t.id == id);
    notifyListeners();
  }

  void _logEvent(String name, Map<String, Object?> params) {
    final entry = '$name ${params.toString()}';
    analyticsLog.add(entry);
    debugPrint('[analytics] $entry');
  }
}
