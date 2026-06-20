import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/profile_theme.dart';
import '../../models/todo.dart';
import '../../state/workspace_controller.dart';

class TodosScreen extends StatefulWidget {
  const TodosScreen({super.key});

  @override
  State<TodosScreen> createState() => _TodosScreenState();
}

class _TodosScreenState extends State<TodosScreen> {
  final _input = TextEditingController();

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _submit(WorkspaceController c) {
    c.addTodo(_input.text);
    _input.clear();
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<WorkspaceController>();
    final t = Theme.of(context).extension<ProfileTheme>()!;
    final todos = controller.todos;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _input,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _submit(controller),
                  decoration: InputDecoration(
                    hintText: 'Add a todo for ${controller.activeProfile.name}...',
                    isDense: true,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                height: 46,
                width: 46,
                child: FilledButton(
                  onPressed: () => _submit(controller),
                  style: FilledButton.styleFrom(
                    padding: EdgeInsets.zero,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(t.cornerRadius),
                    ),
                  ),
                  child: const Icon(Icons.add, size: 20),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: todos.isEmpty
              ? Center(
                  child: Text(
                    'No todos yet in ${controller.activeProfile.name}.',
                    style: const TextStyle(color: Colors.black38),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  itemCount: todos.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (_, i) => _TodoTile(todo: todos[i]),
                ),
        ),
      ],
    );
  }
}

class _TodoTile extends StatelessWidget {
  const _TodoTile({required this.todo});
  final Todo todo;

  @override
  Widget build(BuildContext context) {
    final controller = context.read<WorkspaceController>();
    final t = Theme.of(context).extension<ProfileTheme>()!;
    final checkRadius = t.isMonochrome ? BorderRadius.circular(3) : BorderRadius.circular(40);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(t.cornerRadius),
        border: Border.all(color: Colors.black.withValues(alpha: 0.08)),
      ),
      child: Row(
        children: [
          InkWell(
            onTap: () => controller.toggleTodo(todo.id),
            borderRadius: checkRadius,
            child: Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: todo.done ? t.accent : Colors.transparent,
                borderRadius: checkRadius,
                border: Border.all(
                  color: todo.done ? t.accent : Colors.black26,
                  width: 1.5,
                ),
              ),
              child: todo.done
                  ? const Icon(Icons.check, size: 14, color: Colors.white)
                  : null,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              todo.text,
              style: TextStyle(
                fontSize: 14,
                decoration: todo.done ? TextDecoration.lineThrough : null,
                color: todo.done ? Colors.black38 : Colors.black87,
              ),
            ),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            onPressed: () => controller.deleteTodo(todo.id),
            icon: const Icon(Icons.delete_outline, size: 19, color: Colors.black38),
          ),
        ],
      ),
    );
  }
}
