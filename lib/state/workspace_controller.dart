import 'package:flutter/foundation.dart';

import '../core/analytics/analytics_service.dart';
import '../data/sample_data.dart';
import '../features/events/domain/events_repository.dart';
import '../features/todos/domain/todo_repository.dart';
import '../models/global_event.dart';
import '../models/todo.dart';
import '../models/workspace_profile.dart';

class WorkspaceController extends ChangeNotifier {
  WorkspaceController(
    this._todoRepository,
    this._eventsRepository,
    this._analytics,
  ) {
    _events = SampleData.events();
    _loadEvents();
  }

  final TodoRepository _todoRepository;
  final EventsRepository _eventsRepository;
  final AnalyticsService _analytics;
  late List<GlobalEvent> _events;

  final List<WorkspaceProfile> profiles = SampleData.profiles;

  String _activeProfileId = SampleData.profiles.first.id;
  int _todoCounter = 0;

  final List<String> analyticsLog = [];

  WorkspaceProfile get activeProfile =>
      profiles.firstWhere((p) => p.id == _activeProfileId);

  List<GlobalEvent> get events => List.unmodifiable(_events);

  List<Todo> get todos =>
      List.unmodifiable(_todoRepository.getTodos(_activeProfileId));

  int get doneCount => todos.where((t) => t.done).length;

  int get progressPercent =>
      todos.isEmpty ? 0 : ((doneCount / todos.length) * 100).round();

  GlobalEvent eventById(int id) => _events.firstWhere((e) => e.id == id);

  Future<void> _loadEvents() async {
    try {
      _events = await _eventsRepository.getEvents();
      notifyListeners();
    } catch (_) {
      // keep SampleData fallback on network error
    }
  }

  void switchProfile(String id) {
    if (id == _activeProfileId) return;
    _activeProfileId = id;
    _logEvent('profile_swapped', {'profile': id});
    _analytics.logProfileSwapped(id);
    notifyListeners();
  }

  void addTodo(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    final todo = Todo(id: 'n${_todoCounter++}', text: trimmed);
    _todoRepository.add(_activeProfileId, todo);
    notifyListeners();
  }

  void toggleTodo(String id) {
    _todoRepository.toggle(_activeProfileId, id);
    notifyListeners();
  }

  void deleteTodo(String id) {
    _todoRepository.delete(_activeProfileId, id);
    notifyListeners();
  }

  void _logEvent(String name, Map<String, Object?> params) {
    final entry = '$name ${params.toString()}';
    analyticsLog.add(entry);
    debugPrint('[analytics] $entry');
  }
}
