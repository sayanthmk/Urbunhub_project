import '../../../models/todo.dart';

abstract class TodoRepository {
  Future<void> init(Map<String, List<Todo>> seedData);
  List<Todo> getTodos(String profileId);
  void add(String profileId, Todo todo);
  void toggle(String profileId, String todoId);
  void delete(String profileId, String todoId);
}
