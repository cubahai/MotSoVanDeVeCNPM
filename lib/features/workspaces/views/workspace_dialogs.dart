import 'package:flutter/material.dart';

import '../models/workspace_model.dart';
import '../../../data/datasources/remote/workspace_service.dart';

class WorkspaceDialogs {
  static Future<String?> showCreateWorkspace(BuildContext context) {
    final controller = TextEditingController();
    final formKey = GlobalKey<FormState>();

    return showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Tạo workspace'),
        content: SizedBox(
          width: 380,
          child: Form(
            key: formKey,
            child: TextFormField(
              controller: controller,
              autofocus: true,
              decoration: const InputDecoration(labelText: 'Tên workspace'),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Vui lòng nhập tên workspace'
                  : null,
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(dialogContext, controller.text.trim());
              }
            },
            child: const Text('Tạo workspace'),
          ),
        ],
      ),
    ).whenComplete(controller.dispose);
  }
}

class WorkspaceMembersDialog extends StatefulWidget {
  final WorkspaceModel workspace;
  final String currentUserId;

  const WorkspaceMembersDialog({
    super.key,
    required this.workspace,
    required this.currentUserId,
  });

  @override
  State<WorkspaceMembersDialog> createState() => _WorkspaceMembersDialogState();
}

class _WorkspaceMembersDialogState extends State<WorkspaceMembersDialog> {
  final _emailController = TextEditingController();
  final _service = WorkspaceService();
  late final List<String> _memberIds;
  late final List<String> _memberEmails;
  bool _isLoading = false;
  String? _statusMessage;
  bool _isError = false;

  @override
  void initState() {
    super.initState();
    _memberIds = List.of(widget.workspace.memberIds);
    _memberEmails = List.of(widget.workspace.memberEmails);
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _inviteMember() async {
    final email = _emailController.text.trim().toLowerCase();
    if (email.isEmpty) {
      setState(() {
        _isError = true;
        _statusMessage = 'Vui lòng nhập email thành viên.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _statusMessage = null;
    });

    try {
      final memberId = await _service.addMemberByEmail(
        workspaceId: widget.workspace.id,
        email: email,
      );
      if (!mounted) return;
      _emailController.clear();
      setState(() {
        if (!_memberIds.contains(memberId)) _memberIds.add(memberId);
        if (!_memberEmails.contains(email)) _memberEmails.add(email);
        _isError = false;
        _statusMessage = 'Đã thêm $email vào không gian làm việc!';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isError = true;
        _statusMessage = _friendlyError(e);
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _removeMember(String memberId, String email) async {
    setState(() {
      _isLoading = true;
      _statusMessage = null;
    });

    try {
      await _service.removeMemberFromWorkspace(
        workspaceId: widget.workspace.id,
        memberId: memberId,
        email: email,
      );
      if (!mounted) return;
      setState(() {
        _memberIds.remove(memberId);
        _memberEmails.remove(email);
        _isError = false;
        _statusMessage = 'Đã xóa $email khỏi workspace.';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isError = true;
        _statusMessage = _friendlyError(e);
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String _friendlyError(Object error) {
    final message = error.toString();
    if (message.startsWith('Bad state: ')) {
      return message.substring('Bad state: '.length);
    }
    if (message.startsWith('Exception: ')) {
      return message.substring('Exception: '.length);
    }
    return message;
  }

  @override
  Widget build(BuildContext context) {
    final isOwner = widget.workspace.ownerId == widget.currentUserId;

    return AlertDialog(
      title: Row(
        children: [
          const Icon(Icons.group_outlined, color: Color(0xFF2563EB)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Thành viên — ${widget.workspace.name}',
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
      content: SizedBox(
        width: 480,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (isOwner)
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _emailController,
                      onSubmitted: (_) => _inviteMember(),
                      decoration: const InputDecoration(
                        hintText: 'Nhập email thành viên đã đăng ký...',
                        prefixIcon: Icon(Icons.person_add_outlined, size: 20),
                        isDense: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  FilledButton(
                    onPressed: _isLoading ? null : _inviteMember,
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF2563EB),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 14,
                      ),
                    ),
                    child: Text(_isLoading ? 'Đang thêm...' : 'Mời'),
                  ),
                ],
              ),

            if (_statusMessage != null) ...[
              const SizedBox(height: 10),
              Text(
                _statusMessage!,
                style: TextStyle(
                  fontSize: 13,
                  color: _isError ? Colors.red : const Color(0xFF16A34A),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],

            const Divider(height: 28),
            Text(
              'Danh sách thành viên (${_memberEmails.length})',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: Color(0xFF475569),
              ),
            ),
            const SizedBox(height: 10),

            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 260),
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: _memberEmails.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final email = _memberEmails[index];
                  final uid = index < _memberIds.length
                      ? _memberIds[index]
                      : '';
                  final isWorkspaceOwner = uid == widget.workspace.ownerId;

                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 15,
                          backgroundColor: const Color(0xFF2563EB),
                          child: Text(
                            email.isNotEmpty ? email[0].toUpperCase() : 'U',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            email,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        if (isWorkspaceOwner)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFDBEAFE),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text(
                              'Trưởng nhóm',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF1D4ED8),
                              ),
                            ),
                          )
                        else if (isOwner && uid.isNotEmpty)
                          IconButton(
                            tooltip: 'Xóa khỏi nhóm',
                            icon: const Icon(
                              Icons.remove_circle_outline,
                              size: 18,
                              color: Colors.redAccent,
                            ),
                            onPressed: () async {
                              await _removeMember(uid, email);
                            },
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Đóng'),
        ),
      ],
    );
  }
}
