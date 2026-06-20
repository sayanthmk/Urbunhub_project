import 'package:hive/hive.dart';

import '../../../../models/todo.dart';

part 'todo_dto.g.dart';

@HiveType(typeId: 0)
class TodoDto extends HiveObject {
  TodoDto({required this.id, required this.text, required this.done});

  @HiveField(0)
  String id;

  @HiveField(1)
  String text;

  @HiveField(2)
  bool done;

  Todo toDomain() => Todo(id: id, text: text, done: done);

  static TodoDto fromDomain(Todo t) =>
      TodoDto(id: t.id, text: t.text, done: t.done);
}
