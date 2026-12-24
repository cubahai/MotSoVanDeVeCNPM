import 'package:flutter/material.dart';

import '../../features/tasks/models/task_model.dart';
import '../../features/tasks/models/comment_model.dart';
import '../../data/datasources/remote/auth_service.dart';
import '../../data/datasources/remote/kanban_service.dart';
import 'task_dialog.dart';

class TaskDetailDrawer extends StatefulWidget {
  final String projectId;
  final List<String> memberEmails;
  final TaskModel task;

  const TaskDetailDrawer({
    super.key,
    required this.projectId,
    this.memberEmails = const [],
    required this.task,
  });

  @override
  State<TaskDetailDrawer> createState() => _TaskDetailDrawerState();
}

class _TaskDetailDrawerState extends State<TaskDetailDrawer> {
  final _kanbanService = KanbanService();
  final _commentController = TextEditingController();
  late String _currentStatus;

  @override
  void initState() {
    super.initState();
    _currentStatus = widget.task.status;
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _sendComment() async {
    final text = _commentController.text.trim();
    if (text.isEmpty) return;

    final user = AuthService().currentUser;
    final comment = CommentModel(
      id: '',
      content: text,
      authorEmail: user?.email ?? 'Ẩn danh',
      createdAt: DateTime.now(),
    );

    _commentController.clear();
    await _kanbanService.addComment(widget.projectId, widget.task.id, comment);
  }

  Future<void> _confirmDelete() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xóa công việc?'),
        content: Text('Bạn có chắc muốn xóa "${widget.task.title}" không?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      await _kanbanService.deleteTask(widget.projectId, widget.task.id);
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final task = widget.task;

    return Dialog(
      insetPadding: const EdgeInsets.all(24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 680, maxHeight: 640),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header tiêu đề + nút Sửa / Xóa / Đóng
              Row(
                children: [
                  _buildPriorityBadge(task.priority),
                  const Spacer(),
                  IconButton(
                    tooltip: 'Chỉnh sửa',
                    icon: const Icon(Icons.edit_outlined, size: 20),
                    onPressed: () {
                      Navigator.pop(context);
                      showDialog(
                        context: context,
                        builder: (_) => TaskDialog(
                          projectId: widget.projectId,
                          memberEmails: widget.memberEmails,
                          existingTask: task,
                        ),
                      );
                    },
                  ),
                  IconButton(
                    tooltip: 'Xóa công việc',
                    icon: const Icon(
                      Icons.delete_outline,
                      size: 20,
                      color: Colors.red,
                    ),
                    onPressed: _confirmDelete,
                  ),
                  IconButton(
                    tooltip: 'Đóng',
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                task.title,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 12),

              // Thanh trạng thái & Người phụ trách
              Wrap(
                spacing: 16,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'Trạng thái: ',
                        style: TextStyle(color: Color(0xFF64748B)),
                      ),
                      DropdownButton<String>(
                        value: _currentStatus,
                        underline: const SizedBox(),
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF2563EB),
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 'TODO',
                            child: Text('Cần làm'),
                          ),
                          DropdownMenuItem(
                            value: 'IN_PROGRESS',
                            child: Text('Đang làm'),
                          ),
                          DropdownMenuItem(
                            value: 'DONE',
                            child: Text('Hoàn thành'),
                          ),
                        ],
                        onChanged: (val) async {
                          if (val != null) {
                            setState(() => _currentStatus = val);
                            await _kanbanService.updateTaskStatus(
                              widget.projectId,
                              task.id,
                              val,
                            );
                          }
                        },
                      ),
                    ],
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.person_outline,
                        size: 16,
                        color: Color(0xFF64748B),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        task.assignee.isEmpty ? 'Chưa giao' : task.assignee,
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF334155),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const Divider(height: 24),

              // Mô tả công việc
              const Text(
                'Mô tả',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                  color: Color(0xFF334155),
                ),
              ),
              const SizedBox(height: 6),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Text(
                  task.description.isEmpty
                      ? 'Không có mô tả chi tiết.'
                      : task.description,
                  style: const TextStyle(color: Color(0xFF475569), height: 1.4),
                ),
              ),
              const SizedBox(height: 16),

              // Khu vực bình luận
              const Text(
                'Bình luận & Trao đổi',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                  color: Color(0xFF334155),
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: StreamBuilder<List<CommentModel>>(
                  stream: _kanbanService.getCommentsStream(
                    widget.projectId,
                    task.id,
                  ),
                  builder: (context, snap) {
                    final comments = snap.data ?? [];
                    if (comments.isEmpty) {
                      return const Center(
                        child: Text(
                          'Chưa có bình luận nào. Hãy bắt đầu thảo luận!',
                          style: TextStyle(color: Color(0xFF94A3B8)),
                        ),
                      );
                    }
                    return ListView.separated(
                      itemCount: comments.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, idx) {
                        final c = comments[idx];
                        return Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                c.authorEmail,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12,
                                  color: Color(0xFF2563EB),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                c.content,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: Color(0xFF1E293B),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
              const SizedBox(height: 10),

              // Ô nhập bình luận mới
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _commentController,
                      onSubmitted: (_) => _sendComment(),
                      decoration: const InputDecoration(
                        hintText: 'Viết bình luận...',
                        isDense: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton.icon(
                    onPressed: _sendComment,
                    icon: const Icon(Icons.send_rounded, size: 16),
                    label: const Text('Gửi'),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF2563EB),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPriorityBadge(String priority) {
    Color bg;
    Color fg;
    String label;
    switch (priority) {
      case 'HIGH':
        bg = const Color(0xFFFEE2E2);
        fg = const Color(0xFFDC2626);
        label = 'ƯU TIÊN CAO';
        break;
      case 'LOW':
        bg = const Color(0xFFE0F2FE);
        fg = const Color(0xFF0284C7);
        label = 'ƯU TIÊN THẤP';
        break;
      default:
        bg = const Color(0xFFFEF3C7);
        fg = const Color(0xFFD97706);
        label = 'TRUNG BÌNH';
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: fg),
      ),
    );
  }
}
