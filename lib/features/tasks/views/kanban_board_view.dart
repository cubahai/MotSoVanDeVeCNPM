import 'package:flutter/material.dart';

import '../models/task_model.dart';
import '../../../data/datasources/remote/kanban_service.dart';
import '../../../shared/widgets/task_detail_drawer.dart';
import '../../../shared/widgets/task_dialog.dart';

class KanbanBoardView extends StatelessWidget {
  final String projectId;
  final List<String> memberEmails;
  final List<TaskModel> tasks;

  const KanbanBoardView({
    super.key,
    required this.projectId,
    required this.memberEmails,
    required this.tasks,
  });

  @override
  Widget build(BuildContext context) {
    final todoTasks = tasks.where((t) => t.status == 'TODO').toList();
    final inProgressTasks = tasks
        .where((t) => t.status == 'IN_PROGRESS')
        .toList();
    final doneTasks = tasks.where((t) => t.status == 'DONE').toList();

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: _KanbanColumn(
              projectId: projectId,
              memberEmails: memberEmails,
              title: 'Cần làm',
              statusKey: 'TODO',
              accentColor: const Color(0xFF64748B),
              tasks: todoTasks,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: _KanbanColumn(
              projectId: projectId,
              memberEmails: memberEmails,
              title: 'Đang làm',
              statusKey: 'IN_PROGRESS',
              accentColor: const Color(0xFF2563EB),
              tasks: inProgressTasks,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: _KanbanColumn(
              projectId: projectId,
              memberEmails: memberEmails,
              title: 'Hoàn thành',
              statusKey: 'DONE',
              accentColor: const Color(0xFF16A34A),
              tasks: doneTasks,
            ),
          ),
        ],
      ),
    );
  }
}

class _KanbanColumn extends StatelessWidget {
  final String projectId;
  final List<String> memberEmails;
  final String title;
  final String statusKey;
  final Color accentColor;
  final List<TaskModel> tasks;

  const _KanbanColumn({
    required this.projectId,
    required this.memberEmails,
    required this.title,
    required this.statusKey,
    required this.accentColor,
    required this.tasks,
  });

  @override
  Widget build(BuildContext context) {
    return DragTarget<TaskModel>(
      onWillAcceptWithDetails: (details) => details.data.status != statusKey,
      onAcceptWithDetails: (details) async {
        await KanbanService().updateTaskStatus(
          projectId,
          details.data.id,
          statusKey,
        );
      },
      builder: (context, candidateData, rejectedData) {
        final isHovered = candidateData.isNotEmpty;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: isHovered
                ? const Color(0xFFEFF6FF)
                : const Color(0xFFF1F5F9),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isHovered
                  ? const Color(0xFF2563EB)
                  : const Color(0xFFE2E8F0),
              width: isHovered ? 1.8 : 1,
            ),
          ),
          child: Column(
            children: [
              // Header cột
              Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: accentColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${tasks.length}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF475569),
                      ),
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    tooltip: 'Thêm nhanh vào cột này',
                    icon: const Icon(Icons.add, size: 18),
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (_) => TaskDialog(
                          projectId: projectId,
                          memberEmails: memberEmails,
                          initialStatus: statusKey,
                        ),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Danh sách thẻ trong cột
              Expanded(
                child: tasks.isEmpty
                    ? Center(
                        child: Text(
                          isHovered
                              ? 'Thả thẻ vào đây'
                              : 'Kéo thẻ vào cột này\nhoặc bấm + để thêm',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 13,
                            color: Color(0xFF94A3B8),
                          ),
                        ),
                      )
                    : ListView.separated(
                        itemCount: tasks.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final task = tasks[index];
                          return _DraggableTaskCard(
                            projectId: projectId,
                            memberEmails: memberEmails,
                            task: task,
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DraggableTaskCard extends StatelessWidget {
  final String projectId;
  final List<String> memberEmails;
  final TaskModel task;

  const _DraggableTaskCard({
    required this.projectId,
    required this.memberEmails,
    required this.task,
  });

  @override
  Widget build(BuildContext context) {
    final card = _buildCardContent(context);

    return Draggable<TaskModel>(
      data: task,
      feedback: Material(
        elevation: 6,
        borderRadius: BorderRadius.circular(10),
        child: SizedBox(width: 290, child: card),
      ),
      childWhenDragging: Opacity(opacity: 0.35, child: card),
      child: card,
    );
  }

  Widget _buildCardContent(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: () {
        showDialog(
          context: context,
          builder: (_) => TaskDetailDrawer(
            projectId: projectId,
            memberEmails: memberEmails,
            task: task,
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFE2E8F0)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildPriorityPill(task.priority),
            const SizedBox(height: 8),
            Text(
              task.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
                color: Color(0xFF0F172A),
              ),
            ),
            if (task.description.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                task.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
              ),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(
                  Icons.person_outline,
                  size: 14,
                  color: Color(0xFF94A3B8),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    task.assignee.isEmpty ? 'Chưa giao' : task.assignee,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ),
                const Icon(
                  Icons.chat_bubble_outline,
                  size: 14,
                  color: Color(0xFF94A3B8),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPriorityPill(String priority) {
    Color bg;
    Color fg;
    String text;
    switch (priority) {
      case 'HIGH':
        bg = const Color(0xFFFEE2E2);
        fg = const Color(0xFFDC2626);
        text = 'Cao';
        break;
      case 'LOW':
        bg = const Color(0xFFE0F2FE);
        fg = const Color(0xFF0284C7);
        text = 'Thấp';
        break;
      default:
        bg = const Color(0xFFFEF3C7);
        fg = const Color(0xFFD97706);
        text = 'Trung bình';
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: fg),
      ),
    );
  }
}
