import 'package:flutter/material.dart';
import '../models/task_model.dart';
import '../../projects/models/project_model.dart';
import '../../../data/datasources/remote/auth_service.dart';
import '../../../data/datasources/remote/kanban_service.dart';
import '../../../shared/widgets/task_dialog.dart';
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
  final _searchController = TextEditingController();

  String? _selectedProjectId;
  String _searchQuery = '';
  String _selectedPriority = 'ALL'; // ALL, HIGH, MEDIUM, LOW
  int _viewMode = 0; // 0: Kanban, 1: List View, 2: Dashboard

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// Hộp thoại tạo dự án mới
  Future<void> _showCreateProjectDialog() async {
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
              );
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Tạo dự án'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = _authService.currentUser;
    final userEmail = user?.email ?? 'user@example.com';
    final ownerId = user?.uid ?? '';

    return StreamBuilder<List<ProjectModel>>(
      stream: _kanbanService.getProjectsStream(ownerId),
      builder: (context, projectSnap) {
        final projects = projectSnap.data ?? [];

        // Tự động chọn dự án đầu tiên nếu chưa chọn dự án nào
        ProjectModel? selectedProject;
        if (projects.isNotEmpty) {
          selectedProject = projects.firstWhere(
            (p) => p.id == _selectedProjectId,
            orElse: () => projects.first,
          );
          _selectedProjectId = selectedProject.id;
        } else {
          _selectedProjectId = null;
        }

        return Scaffold(
          body: Row(
            children: [
              // 1. SIDEBAR BÊN TRÁI (260px)
              ProjectSidebarView(
                projects: projects,
                selectedProject: selectedProject,
                userEmail: userEmail,
                onProjectSelected: (projectId) =>
                    setState(() => _selectedProjectId = projectId),
                onCreateProject: _showCreateProjectDialog,
                onSignOut: () {
                  _authService.signOut();
                },
              ),

              // 2. VÙNG NỘI DUNG CHÍNH BÊN PHẢI
              Expanded(
                child: selectedProject == null
                    ? _buildEmptyProjectState()
                    : StreamBuilder<List<TaskModel>>(
                        stream:
                            _kanbanService.getTasksStream(selectedProject.id),
                        builder: (context, taskSnap) {
                          final allTasks = taskSnap.data ?? [];

                          // Tính % hoàn thành
                          final doneCount = allTasks
                              .where((t) => t.status == 'DONE')
                              .length;
                          final progress = allTasks.isEmpty
                              ? 0.0
                              : doneCount / allTasks.length;

                          // Lọc theo từ khóa và mức độ ưu tiên
                          final filteredTasks = allTasks.where((task) {
                            final matchesQuery = _searchQuery.isEmpty ||
                                task.title
                                    .toLowerCase()
                                    .contains(_searchQuery.toLowerCase()) ||
                                task.description
                                    .toLowerCase()
                                    .contains(_searchQuery.toLowerCase());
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
                              ),
                              Expanded(
                                child: _buildMainContent(
                                  selectedProject,
                                  filteredTasks,
                                  allTasks,
                                ),
                              ),
                            ],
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

  // ==================== TOP HEADER BAR ====================
  Widget _buildTopHeader(
    ProjectModel project,
    double progress,
    int totalTasks,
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
                          contentPadding:
                              const EdgeInsets.symmetric(vertical: 0),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(20),
                            borderSide:
                                const BorderSide(color: Color(0xFFE2E8F0)),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(20),
                            borderSide:
                                const BorderSide(color: Color(0xFFE2E8F0)),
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
                            value: 'ALL', child: Text('Độ ưu tiên')),
                        DropdownMenuItem(value: 'HIGH', child: Text('Cao')),
                        DropdownMenuItem(
                            value: 'MEDIUM', child: Text('Trung bình')),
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
                builder: (_) => TaskDialog(projectId: project.id),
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
  ) {
    switch (_viewMode) {
      case 1:
        return TaskListView(
          projectId: project.id,
          tasks: filteredTasks,
        );
      case 2:
        return DashboardView(
          projectName: project.name,
          tasks: allTasks,
        );
      default:
        return KanbanBoardView(
          projectId: project.id,
          tasks: filteredTasks,
        );
    }
  }

  Widget _buildEmptyProjectState() {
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
            onPressed: _showCreateProjectDialog,
            icon: const Icon(Icons.add),
            label: const Text('Tạo dự án mới'),
          ),
        ],
      ),
    );
  }
}