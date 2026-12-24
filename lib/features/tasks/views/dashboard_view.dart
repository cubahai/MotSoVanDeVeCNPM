import 'package:flutter/material.dart';

import '../models/task_model.dart';

class DashboardView extends StatelessWidget {
  final String projectName;
  final List<String> memberEmails;
  final List<TaskModel> tasks;

  const DashboardView({
    super.key,
    required this.projectName,
    required this.memberEmails,
    required this.tasks,
  });

  @override
  Widget build(BuildContext context) {
    final total = tasks.length;
    final todo = tasks.where((t) => t.status == 'TODO').length;
    final inProgress = tasks.where((t) => t.status == 'IN_PROGRESS').length;
    final done = tasks.where((t) => t.status == 'DONE').length;

    final high = tasks.where((t) => t.priority == 'HIGH').length;
    final medium = tasks.where((t) => t.priority == 'MEDIUM').length;
    final low = tasks.where((t) => t.priority == 'LOW').length;
    final assignees = {
      ...memberEmails,
      ...tasks
          .map((task) => task.assigneeEmail)
          .where((email) => email.isNotEmpty),
    };

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Tổng quan tiến độ — $projectName',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 18),

          // 4 Thẻ chỉ số KPI
          Row(
            children: [
              _buildStatCard(
                'Tổng công việc',
                total,
                Icons.assignment_outlined,
                const Color(0xFF2563EB),
              ),
              const SizedBox(width: 16),
              _buildStatCard(
                'Cần làm',
                todo,
                Icons.radio_button_unchecked,
                const Color(0xFF64748B),
              ),
              const SizedBox(width: 16),
              _buildStatCard(
                'Đang làm',
                inProgress,
                Icons.timelapse_rounded,
                const Color(0xFFD97706),
              ),
              const SizedBox(width: 16),
              _buildStatCard(
                'Hoàn thành',
                done,
                Icons.check_circle_outline,
                const Color(0xFF16A34A),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // 2 Khối biểu đồ phân tích
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _buildBreakdownCard(
                  title: 'Phân bổ theo trạng thái',
                  items: [
                    _BarItem('Cần làm', todo, total, const Color(0xFF64748B)),
                    _BarItem(
                      'Đang làm',
                      inProgress,
                      total,
                      const Color(0xFF2563EB),
                    ),
                    _BarItem(
                      'Hoàn thành',
                      done,
                      total,
                      const Color(0xFF16A34A),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: _buildBreakdownCard(
                  title: 'Phân bổ theo độ ưu tiên',
                  items: [
                    _BarItem(
                      'Ưu tiên cao',
                      high,
                      total,
                      const Color(0xFFDC2626),
                    ),
                    _BarItem(
                      'Trung bình',
                      medium,
                      total,
                      const Color(0xFFD97706),
                    ),
                    _BarItem(
                      'Ưu tiên thấp',
                      low,
                      total,
                      const Color(0xFF0284C7),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _buildBreakdownCard(
            title: 'Phân bổ theo người phụ trách',
            items: [
              ...assignees.map(
                (email) => _BarItem(
                  email,
                  tasks.where((task) => task.assigneeEmail == email).length,
                  total,
                  const Color(0xFF2563EB),
                ),
              ),
              if (tasks.any((task) => task.assigneeEmail.isEmpty))
                _BarItem(
                  'Chưa giao',
                  tasks.where((task) => task.assigneeEmail.isEmpty).length,
                  total,
                  const Color(0xFF94A3B8),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String label, int count, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 14),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$count',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0F172A),
                  ),
                ),
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF64748B),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBreakdownCard({
    required String title,
    required List<_BarItem> items,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 18),
          ...items.map((item) {
            final ratio = item.total == 0 ? 0.0 : item.count / item.total;
            final percent = (ratio * 100).round();
            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        item.label,
                        style: const TextStyle(
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF334155),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '${item.count} ($percent%)',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: ratio,
                      minHeight: 10,
                      backgroundColor: const Color(0xFFF1F5F9),
                      valueColor: AlwaysStoppedAnimation(item.color),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _BarItem {
  final String label;
  final int count;
  final int total;
  final Color color;

  _BarItem(this.label, this.count, this.total, this.color);
}
