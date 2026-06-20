import 'package:hive/hive.dart';
import 'package:injectable/injectable.dart';

import '../../../models/todo.dart';
import '../domain/todo_repository.dart';
import 'dto/todo_dto.dart';

@LazySingleton(as: TodoRepository)
class HiveTodoRepository implements TodoRepository {
  static String _boxKey(String profileId) => 'todos_$profileId';

  @override
  Future<void> init(Map<String, List<Todo>> seedData) async {
    for (final entry in seedData.entries) {
      final box = await Hive.openBox<TodoDto>(_boxKey(entry.key));
      if (box.isEmpty) {
        for (final todo in entry.value) {
          await box.put(todo.id, TodoDto.fromDomain(todo));
        }
      }
    }
  }

  @override
  List<Todo> getTodos(String profileId) {
    if (!Hive.isBoxOpen(_boxKey(profileId))) return [];
    return Hive.box<TodoDto>(_boxKey(profileId))
        .values
        .map((dto) => dto.toDomain())
        .toList();
  }

  @override
  void add(String profileId, Todo todo) {
    Hive.box<TodoDto>(_boxKey(profileId)).put(todo.id, TodoDto.fromDomain(todo));
  }

  @override
  void toggle(String profileId, String todoId) {
    final box = Hive.box<TodoDto>(_boxKey(profileId));
    final dto = box.get(todoId);
    if (dto == null) return;
    box.put(todoId, TodoDto(id: dto.id, text: dto.text, done: !dto.done));
  }

  @override
  void delete(String profileId, String todoId) {
    Hive.box<TodoDto>(_boxKey(profileId)).delete(todoId);
  }
}
