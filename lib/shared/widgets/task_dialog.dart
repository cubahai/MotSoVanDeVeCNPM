import 'package:flutter/material.dart';

import '../../features/tasks/models/task_model.dart';
import '../../data/datasources/remote/auth_service.dart';
import '../../data/datasources/remote/kanban_service.dart';

class TaskDialog extends StatefulWidget {
  final String projectId;
  final List<String> memberEmails;
  final TaskModel? existingTask;
  final String initialStatus;

  const TaskDialog({
    super.key,
    required this.projectId,
    this.memberEmails = const [],
    this.existingTask,
    this.initialStatus = 'TODO',
  });

  @override
  State<TaskDialog> createState() => _TaskDialogState();
}

class _TaskDialogState extends State<TaskDialog> {
  final _formKey = GlobalKey<FormState>();
  final _kanbanService = KanbanService();
  late final TextEditingController _titleController;
  late final TextEditingController _descController;

  late String _status;
  late String _priority;
  late String _assigneeEmail;
  late DateTime _dueDate;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final t = widget.existingTask;
    _titleController = TextEditingController(text: t?.title ?? '');
    _descController = TextEditingController(text: t?.description ?? '');
    _assigneeEmail =
        (t?.assigneeEmail ?? (AuthService().currentUser?.email ?? ''))
            .toLowerCase();
    _status = t?.status ?? widget.initialStatus;
    _priority = t?.priority ?? 'MEDIUM';
    _dueDate = t?.dueDate ?? DateTime.now().add(const Duration(days: 3));
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _pickDueDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() => _dueDate = picked);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    try {
      final task = TaskModel(
        id: widget.existingTask?.id ?? '',
        title: _titleController.text.trim(),
        description: _descController.text.trim(),
        status: _status,
        priority: _priority,
        assigneeEmail: _assigneeEmail,
        dueDate: _dueDate,
        createdAt: widget.existingTask?.createdAt ?? DateTime.now(),
      );

      if (widget.existingTask == null) {
        await _kanbanService.addTask(widget.projectId, task);
      } else {
        await _kanbanService.updateTask(widget.projectId, task);
      }

      if (mounted) Navigator.pop(context);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existingTask != null;
    final dateText =
        '${_dueDate.day.toString().padLeft(2, '0')}/${_dueDate.month.toString().padLeft(2, '0')}/${_dueDate.year}';

    return AlertDialog(
      title: Text(isEdit ? 'Chỉnh sửa công việc' : 'Thêm công việc mới'),
      content: SizedBox(
        width: 480,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  controller: _titleController,
                  decoration: const InputDecoration(
                    labelText: 'Tiêu đề công việc *',
                    hintText: 'VD: Thiết kế giao diện trang thanh toán',
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Vui lòng nhập tiêu đề'
                      : null,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _descController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Mô tả chi tiết',
                    hintText: 'Yêu cầu kỹ thuật, tiêu chí hoàn thành...',
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _status,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Trạng thái',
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
                        onChanged: (val) {
                          if (val != null) setState(() => _status = val);
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _priority,
                        decoration: const InputDecoration(
                          labelText: 'Độ ưu tiên',
                        ),
                        items: const [
                          DropdownMenuItem(value: 'HIGH', child: Text('Cao')),
                          DropdownMenuItem(
                            value: 'MEDIUM',
                            child: Text('Trung bình'),
                          ),
                          DropdownMenuItem(value: 'LOW', child: Text('Thấp')),
                        ],
                        onChanged: (val) {
                          if (val != null) setState(() => _priority = val);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  initialValue: _assigneeEmail,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Người phụ trách',
                    prefixIcon: Icon(Icons.person_outline, size: 20),
                  ),
                  items: [
                    const DropdownMenuItem(value: '', child: Text('Chưa giao')),
                    ...{
                      ...widget.memberEmails,
                      if (_assigneeEmail.isNotEmpty) _assigneeEmail,
                    }.map(
                      (email) => DropdownMenuItem(
                        value: email,
                        child: Text(email, overflow: TextOverflow.ellipsis),
                      ),
                    ),
                  ],
                  onChanged: (email) {
                    if (email != null) setState(() => _assigneeEmail = email);
                  },
                ),
                const SizedBox(height: 14),
                InkWell(
                  onTap: _pickDueDate,
                  borderRadius: BorderRadius.circular(8),
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Hạn hoàn thành',
                      prefixIcon: Icon(Icons.calendar_today_outlined, size: 18),
                    ),
                    child: Text(dateText, style: const TextStyle(fontSize: 14)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSaving ? null : () => Navigator.pop(context),
          child: const Text('Hủy'),
        ),
        FilledButton(
          onPressed: _isSaving ? null : _save,
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFF2563EB),
          ),
          child: Text(
            _isSaving ? 'Đang lưu...' : (isEdit ? 'Cập nhật' : 'Tạo công việc'),
          ),
        ),
      ],
    );
  }
}
