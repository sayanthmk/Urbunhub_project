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
  final _focus = FocusNode();

  @override
  void dispose() {
    _input.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _submit(WorkspaceController c) {
    final text = _input.text.trim();
    if (text.isEmpty) return;
    c.addTodo(text);
    _input.clear();
    _focus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<WorkspaceController>();
    final t = Theme.of(context).extension<ProfileTheme>()!;
    final todos = controller.todos;
    final done = controller.doneCount;

    return Column(
      children: [
        // ── input bar ──────────────────────────────────────────────────
        Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(
              bottom: BorderSide(color: Color(0x0F000000)),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _input,
                  focusNode: _focus,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _submit(controller),
                  style: const TextStyle(fontSize: 14),
                  decoration: InputDecoration(
                    hintText:
                        'New task for ${controller.activeProfile.name}…',
                    hintStyle: const TextStyle(
                      color: Colors.black38,
                      fontSize: 14,
                    ),
                    isDense: true,
                    border: OutlineInputBorder(
                      borderRadius:
                          BorderRadius.circular(t.cornerRadius),
                      borderSide: BorderSide.none,
                    ),
                    filled: true,
                    fillColor: const Color(0xFFF2F2EF),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 11,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                height: 44,
                width: 44,
                child: FilledButton(
                  onPressed: () => _submit(controller),
                  style: FilledButton.styleFrom(
                    padding: EdgeInsets.zero,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(t.cornerRadius),
                    ),
                  ),
                  child: const Icon(Icons.add_rounded, size: 22),
                ),
              ),
            ],
          ),
        ),

        // ── progress summary ──────────────────────────────────────────
        if (todos.isNotEmpty)
          Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: [
                Text(
                  '$done of ${todos.length} completed',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.black45,
                  ),
                ),
                const Spacer(),
                if (done == todos.length && todos.isNotEmpty)
                  const Row(
                    children: [
                      Icon(Icons.check_circle_rounded,
                          size: 13, color: Color(0xFF34C759)),
                      SizedBox(width: 4),
                      Text(
                        'All done!',
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF34C759),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),

        // ── list ───────────────────────────────────────────────────────
        Expanded(
          child: todos.isEmpty
              ? _EmptyState(profile: controller.activeProfile.name)
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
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
    final checkRadius =
        t.isMonochrome ? BorderRadius.circular(3) : BorderRadius.circular(40);

    return Dismissible(
      key: ValueKey(todo.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: const Color(0xFFFF3B30),
          borderRadius: BorderRadius.circular(t.cornerRadius),
        ),
        child: const Icon(Icons.delete_outline_rounded,
            color: Colors.white, size: 22),
      ),
      onDismissed: (_) => controller.deleteTodo(todo.id),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(t.cornerRadius),
          border: Border.all(
            color: todo.done
                ? Colors.black.withValues(alpha: 0.05)
                : Colors.black.withValues(alpha: 0.09),
          ),
        ),
        child: Row(
          children: [
            GestureDetector(
              onTap: () => controller.toggleTodo(todo.id),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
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
                    ? const Icon(Icons.check_rounded,
                        size: 13, color: Colors.white)
                    : null,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                todo.text,
                style: TextStyle(
                  fontSize: 14,
                  height: 1.4,
                  decoration:
                      todo.done ? TextDecoration.lineThrough : null,
                  decorationColor: Colors.black38,
                  color: todo.done ? Colors.black38 : Colors.black87,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.profile});
  final String profile;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).extension<ProfileTheme>()!;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: t.accentSoft,
              shape: t.isMonochrome ? BoxShape.rectangle : BoxShape.circle,
              borderRadius: t.isMonochrome ? BorderRadius.circular(8) : null,
            ),
            child: Icon(Icons.checklist_rounded,
                size: 30, color: t.accentDark),
          ),
          const SizedBox(height: 14),
          Text(
            'No tasks yet',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.black.withValues(alpha: 0.55),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Add your first task for $profile',
            style: const TextStyle(fontSize: 13, color: Colors.black38),
          ),
        ],
      ),
    );
  }
}
