import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mini_jira/features/projects/models/project_model.dart';
import 'package:mini_jira/features/projects/views/project_sidebar_view.dart';
import 'package:mini_jira/features/tasks/models/task_model.dart';
import 'package:mini_jira/features/tasks/views/dashboard_view.dart';
import 'package:mini_jira/features/workspaces/models/workspace_model.dart';

void main() {
  testWidgets(
    'Workspace sidebar ignores a selected workspace not in the stream',
    (tester) async {
      final workspace = WorkspaceModel(
        id: 'workspace-1',
        name: 'Nhóm phát triển',
        description: '',
        ownerId: 'owner-1',
        memberIds: const ['owner-1'],
        memberEmails: const ['owner@example.com'],
        createdAt: DateTime(2026, 12, 25),
      );
      final staleSelectedWorkspace = WorkspaceModel(
        id: 'not-in-stream',
        name: 'Workspace cũ',
        description: '',
        ownerId: 'owner-1',
        memberIds: const ['owner-1'],
        memberEmails: const ['owner@example.com'],
        createdAt: DateTime(2026, 12, 25),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ProjectSidebarView(
              workspaces: [workspace],
              selectedWorkspace: staleSelectedWorkspace,
              projects: const <ProjectModel>[],
              selectedProject: null,
              userEmail: 'owner@example.com',
              onProjectSelected: (_) {},
              onWorkspaceSelected: (_) {},
              onCreateWorkspace: () {},
              onAddMember: () {},
              onCreateProject: () {},
              onSignOut: () {},
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(find.text('Workspace'), findsOneWidget);
    },
  );

  testWidgets('Dashboard shows workload for workspace members', (tester) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final dueDate = DateTime(2026, 12, 31);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DashboardView(
            projectName: 'Mini Jira',
            memberEmails: const ['dev@example.com', 'qa@example.com'],
            tasks: [
              TaskModel(
                id: '1',
                title: 'Task one',
                description: '',
                status: 'TODO',
                priority: 'HIGH',
                assigneeEmail: 'dev@example.com',
                dueDate: dueDate,
              ),
              TaskModel(
                id: '2',
                title: 'Task two',
                description: '',
                status: 'IN_PROGRESS',
                priority: 'MEDIUM',
                assigneeEmail: 'dev@example.com',
                dueDate: dueDate,
              ),
              TaskModel(
                id: '3',
                title: 'Task three',
                description: '',
                status: 'DONE',
                priority: 'LOW',
                assigneeEmail: '',
                dueDate: dueDate,
              ),
            ],
          ),
        ),
      ),
    );

    final workloadCard = find
        .ancestor(
          of: find.text('Phân bổ theo người phụ trách'),
          matching: find.byType(Container),
        )
        .first;
    expect(
      find.descendant(of: workloadCard, matching: find.text('dev@example.com')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: workloadCard, matching: find.text('qa@example.com')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: workloadCard, matching: find.text('Chưa giao')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: workloadCard, matching: find.text('2 (67%)')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: workloadCard, matching: find.text('0 (0%)')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: workloadCard, matching: find.text('1 (33%)')),
      findsOneWidget,
    );
  });
}
