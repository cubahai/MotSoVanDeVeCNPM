import 'package:flutter/material.dart';

import '../models/task_model.dart';
import '../../projects/models/project_model.dart';
import '../../../data/datasources/remote/auth_service.dart';
import '../../../data/datasources/remote/kanban_service.dart';
import '../../../data/datasources/remote/workspace_service.dart';
import '../../../shared/widgets/task_dialog.dart';
import '../../workspaces/models/workspace_model.dart';
import '../../workspaces/views/workspace_dialogs.dart';
import 'kanban_board_view.dart';
import 'task_list_view.dart';
import 'dashboard_view.dart';
import '../../projects/views/project_sidebar_view.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _authService = AuthService();
  final _kanbanService = KanbanService();
  final _workspaceService = WorkspaceService();
  final _searchController = TextEditingController();

  String? _selectedWorkspaceId;
  String? _selectedProjectId;
  String? _migrationError;
  String _searchQuery = '';
  String _selectedPriority = 'ALL'; // ALL, HIGH, MEDIUM, LOW
  int _viewMode = 0; // 0: Kanban, 1: List View, 2: Dashboard

  @override
  void initState() {
    super.initState();
    _migrateLegacyProjects();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// Hộp thoại tạo dự án mới
  Future<void> _showCreateProjectDialog(WorkspaceModel workspace) async {
    final nameController = TextEditingController();
    final descController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Tạo dự án mới'),
        content: SizedBox(
          width: 420,
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Tên dự án *',
                    hintText: 'VD: Website Thương Mại Điện Tử',
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Vui lòng nhập tên dự án'
                      : null,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: descController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Mô tả ngắn',
                    hintText: 'Mục tiêu hoặc phạm vi dự án...',
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () async {
              if (!formKey.currentState!.validate()) return;
              final uid = _authService.currentUser?.uid ?? '';
              await _kanbanService.createProject(
                nameController.text,
                descController.text,
                uid,
                workspace.id,
              );
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Tạo dự án'),
          ),
        ],
      ),
    );
  }

  Future<void> _createWorkspace() async {
    final name = await WorkspaceDialogs.showCreateWorkspace(context);
    if (name == null || !mounted) return;

    try {
      final workspaceId = await _workspaceService.createWorkspace(
        name: name,
        ownerId: _authService.currentUser!.uid,
        ownerEmail: _authService.currentUser!.email ?? '',
      );
      if (mounted) setState(() => _selectedWorkspaceId = workspaceId);
    } catch (error) {
      _showError('Không thể tạo workspace: $error');
    }
  }

  Future<void> _addWorkspaceMember(WorkspaceModel workspace) async {
    final userId = _authService.currentUser?.uid;
    if (userId == null) return;
    await showDialog<void>(
      context: context,
      builder: (context) =>
          WorkspaceMembersDialog(workspace: workspace, currentUserId: userId),
    );
  }

  Future<void> _migrateLegacyProjects() async {
    final user = _authService.currentUser;
    if (user == null) return;

    try {
      await _workspaceService.migrateLegacyProjects(
        userId: user.uid,
        userEmail: user.email ?? '',
      );
      if (mounted && _migrationError != null) {
        setState(() => _migrationError = null);
      }
    } catch (error) {
      if (mounted) setState(() => _migrationError = error.toString());
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Widget _buildWorkspaceScaffold({
    required List<WorkspaceModel> workspaces,
    required WorkspaceModel? selectedWorkspace,
    required List<ProjectModel> projects,
    required ProjectModel? selectedProject,
    required String userEmail,
    required Widget content,
  }) {
    return Scaffold(
      body: Column(
        children: [
          if (_migrationError != null)
            MaterialBanner(
              content: Text('Không thể chuyển dự án cũ: $_migrationError'),
              actions: [
                TextButton(
                  onPressed: _migrateLegacyProjects,
                  child: const Text('Thử lại'),
                ),
              ],
            ),
          Expanded(
            child: Row(
              children: [
                ProjectSidebarView(
                  workspaces: workspaces,
                  selectedWorkspace: selectedWorkspace,
                  projects: projects,
                  selectedProject: selectedProject,
                  userEmail: userEmail,
                  onProjectSelected: (projectId) =>
                      setState(() => _selectedProjectId = projectId),
                  onWorkspaceSelected: (workspaceId) {
                    setState(() {
                      _selectedWorkspaceId = workspaceId;
                      _selectedProjectId = null;
                    });
                  },
                  onCreateWorkspace: _createWorkspace,
                  onAddMember: () {
                    if (selectedWorkspace != null) {
                      _addWorkspaceMember(selectedWorkspace);
                    }
                  },
                  onCreateProject: () {
                    if (selectedWorkspace != null) {
                      _showCreateProjectDialog(selectedWorkspace);
                    }
                  },
                  onSignOut: _authService.signOut,
                ),
                Expanded(child: content),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = _authService.currentUser;
    final userEmail = user?.email ?? 'user@example.com';
    final userId = user?.uid ?? '';

    return StreamBuilder<List<WorkspaceModel>>(
      stream: _workspaceService.getWorkspacesStream(userId),
      builder: (context, workspaceSnap) {
        if (workspaceSnap.hasError) {
          return Scaffold(
            body: Center(
              child: Text('Không thể tải workspace: ${workspaceSnap.error}'),
            ),
          );
        }
        if (!workspaceSnap.hasData) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final workspaces = workspaceSnap.data!;
        WorkspaceModel? selectedWorkspace;
        if (workspaces.isNotEmpty) {
          selectedWorkspace = workspaces.firstWhere(
            (workspace) => workspace.id == _selectedWorkspaceId,
            orElse: () => workspaces.first,
          );
        }

        if (selectedWorkspace == null) {
          return _buildWorkspaceScaffold(
            workspaces: workspaces,
            selectedWorkspace: null,
            projects: const [],
            selectedProject: null,
            userEmail: userEmail,
            content: _buildEmptyWorkspaceState(),
          );
        }

        return StreamBuilder<List<ProjectModel>>(
          stream: _kanbanService.getProjectsStream(selectedWorkspace.id),
          builder: (context, projectSnap) {
            if (projectSnap.hasError) {
              return _buildWorkspaceScaffold(
                workspaces: workspaces,
                selectedWorkspace: selectedWorkspace,
                projects: const [],
                selectedProject: null,
                userEmail: userEmail,
                content: Center(
                  child: Text('Không thể tải dự án: ${projectSnap.error}'),
                ),
              );
            }
            final projects = projectSnap.data ?? [];
            ProjectModel? selectedProject;
            if (projects.isNotEmpty) {
              selectedProject = projects.firstWhere(
                (project) => project.id == _selectedProjectId,
                orElse: () => projects.first,
              );
              _selectedProjectId = selectedProject.id;
            } else {
              _selectedProjectId = null;
            }

            return _buildWorkspaceScaffold(
              workspaces: workspaces,
              selectedWorkspace: selectedWorkspace,
              projects: projects,
              selectedProject: selectedProject,
              userEmail: userEmail,
              content: selectedProject == null
                  ? _buildEmptyProjectState(selectedWorkspace!)
                  : StreamBuilder<List<TaskModel>>(
                      stream: _kanbanService.getTasksStream(selectedProject.id),
                      builder: (context, taskSnap) {
                        if (taskSnap.hasError) {
                          return Center(
                            child: Text(
                              'Không thể tải công việc: ${taskSnap.error}',
                            ),
                          );
                        }
                        final allTasks = taskSnap.data ?? [];
                        final doneCount = allTasks
                            .where((task) => task.status == 'DONE')
                            .length;
                        final progress = allTasks.isEmpty
                            ? 0.0
                            : doneCount / allTasks.length;
                        final filteredTasks = allTasks.where((task) {
                          final matchesQuery =
                              _searchQuery.isEmpty ||
                              task.title.toLowerCase().contains(
                                _searchQuery.toLowerCase(),
                              ) ||
                              task.description.toLowerCase().contains(
                                _searchQuery.toLowerCase(),
                              );
                          final matchesPriority =
                              _selectedPriority == 'ALL' ||
                              task.priority == _selectedPriority;
                          return matchesQuery && matchesPriority;
                        }).toList();

                        return Column(
                          children: [
                            _buildTopHeader(
                              selectedProject!,
                              progress,
                              allTasks.length,
                              selectedWorkspace!.memberEmails,
                            ),
                            Expanded(
                              child: _buildMainContent(
                                selectedProject,
                                filteredTasks,
                                allTasks,
                                selectedWorkspace.memberEmails,
                              ),
                            ),
                          ],
                        );
                      },
                    ),
            );
          },
        );
      },
    );
  }

  // ==================== TOP HEADER BAR ====================
  Widget _buildTopHeader(
    ProjectModel project,
    double progress,
    int totalTasks,
    List<String> memberEmails,
  ) {
    final percentText = '${(progress * 100).round()}%';

    return Container(
      height: 68,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Color(0xFFE2E8F0))),
      ),
      child: Row(
        children: [
          // Bên trái: Tên dự án + Thanh tiến độ
          SizedBox(
            width: 190,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  project.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 6,
                          backgroundColor: const Color(0xFFE2E8F0),
                          valueColor: const AlwaysStoppedAnimation(
                            Color(0xFF16A34A),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '$percentText ($totalTasks)',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(width: 16),

          // Ở giữa: Ô tìm kiếm co giãn + Dropdown lọc ưu tiên
          Expanded(
            child: Row(
              children: [
                Expanded(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 240),
                    child: SizedBox(
                      height: 38,
                      child: TextField(
                        controller: _searchController,
                        onChanged: (val) => setState(() => _searchQuery = val),
                        decoration: InputDecoration(
                          hintText: 'Tìm kiếm công việc...',
                          hintStyle: const TextStyle(fontSize: 13),
                          prefixIcon: const Icon(Icons.search, size: 18),
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 0,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(20),
                            borderSide: const BorderSide(
                              color: Color(0xFFE2E8F0),
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(20),
                            borderSide: const BorderSide(
                              color: Color(0xFFE2E8F0),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  height: 38,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _selectedPriority,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF334155),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'ALL',
                          child: Text('Độ ưu tiên'),
                        ),
                        DropdownMenuItem(value: 'HIGH', child: Text('Cao')),
                        DropdownMenuItem(
                          value: 'MEDIUM',
                          child: Text('Trung bình'),
                        ),
                        DropdownMenuItem(value: 'LOW', child: Text('Thấp')),
                      ],
                      onChanged: (val) {
                        if (val != null) {
                          setState(() => _selectedPriority = val);
                        }
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 12),

          // Bên phải: Chuyển chế độ xem + Nút + Thêm công việc
          SegmentedButton<int>(
            segments: const [
              ButtonSegment(
                value: 0,
                icon: Icon(Icons.view_kanban_outlined, size: 16),
                label: Text('Kanban'),
              ),
              ButtonSegment(
                value: 1,
                icon: Icon(Icons.table_rows_outlined, size: 16),
                label: Text('Danh sách'),
              ),
              ButtonSegment(
                value: 2,
                icon: Icon(Icons.bar_chart_rounded, size: 16),
                label: Text('Thống kê'),
              ),
            ],
            selected: {_viewMode},
            onSelectionChanged: (set) => setState(() => _viewMode = set.first),
            style: ButtonStyle(
              visualDensity: VisualDensity.compact,
              textStyle: WidgetStateProperty.all(
                const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
              ),
            ),
          ),
          const SizedBox(width: 12),
          FilledButton.icon(
            onPressed: () {
              showDialog(
                context: context,
                builder: (_) => TaskDialog(
                  projectId: project.id,
                  memberEmails: memberEmails,
                ),
              );
            },
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Thêm công việc'),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF2563EB),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==================== VÙNG HIỂN THỊ 3 CHẾ ĐỘ ====================
  Widget _buildMainContent(
    ProjectModel project,
    List<TaskModel> filteredTasks,
    List<TaskModel> allTasks,
    List<String> memberEmails,
  ) {
    switch (_viewMode) {
      case 1:
        return TaskListView(
          projectId: project.id,
          memberEmails: memberEmails,
          tasks: filteredTasks,
        );
      case 2:
        return DashboardView(
          projectName: project.name,
          memberEmails: memberEmails,
          tasks: allTasks,
        );
      default:
        return KanbanBoardView(
          projectId: project.id,
          memberEmails: memberEmails,
          tasks: filteredTasks,
        );
    }
  }

  Widget _buildEmptyProjectState(WorkspaceModel workspace) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.folder_open_rounded,
            size: 64,
            color: Color(0xFFCBD5E1),
          ),
          const SizedBox(height: 16),
          const Text(
            'Chưa có dự án nào',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF334155),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Hãy tạo dự án đầu tiên để bắt đầu quản lý công việc.',
            style: TextStyle(color: Color(0xFF64748B)),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: () => _showCreateProjectDialog(workspace),
            icon: const Icon(Icons.add),
            label: const Text('Tạo dự án mới'),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyWorkspaceState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.groups_outlined, size: 64, color: Color(0xFFCBD5E1)),
          const SizedBox(height: 16),
          const Text(
            'Chưa có workspace nào',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF334155),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Tạo workspace để tổ chức dự án và mời thành viên cùng làm việc.',
            style: TextStyle(color: Color(0xFF64748B)),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: _createWorkspace,
            icon: const Icon(Icons.add_business_outlined),
            label: const Text('Tạo workspace'),
          ),
        ],
      ),
    );
  }
}
