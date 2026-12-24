import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../features/projects/models/project_model.dart';
import '../../../features/tasks/models/task_model.dart';
import '../../../features/tasks/models/comment_model.dart';

class KanbanService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ==================== PROJECTS ====================
  Stream<List<ProjectModel>> getProjectsStream(String workspaceId) {
    return _db
        .collection('projects')
        .where('workspaceId', isEqualTo: workspaceId)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => ProjectModel.fromFirestore(doc))
              .toList(),
        );
  }

  Future<void> createProject(
    String name,
    String description,
    String ownerId,
    String workspaceId,
  ) async {
    await _db.collection('projects').add({
      'name': name.trim(),
      'description': description.trim(),
      'ownerId': ownerId,
      'workspaceId': workspaceId,
      'createdAt': Timestamp.now(),
    });
  }

  // ==================== TASKS ====================
  Stream<List<TaskModel>> getTasksStream(String projectId) {
    return _db
        .collection('projects')
        .doc(projectId)
        .collection('tasks')
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) => TaskModel.fromFirestore(doc)).toList(),
        );
  }

  Future<void> addTask(String projectId, TaskModel task) async {
    await _db
        .collection('projects')
        .doc(projectId)
        .collection('tasks')
        .add(task.toMap());
  }

  Future<void> updateTask(String projectId, TaskModel task) async {
    await _db
        .collection('projects')
        .doc(projectId)
        .collection('tasks')
        .doc(task.id)
        .update(task.toMap());
  }

  Future<void> updateTaskStatus(
    String projectId,
    String taskId,
    String newStatus,
  ) async {
    await _db
        .collection('projects')
        .doc(projectId)
        .collection('tasks')
        .doc(taskId)
        .update({'status': newStatus});
  }

  Future<void> deleteTask(String projectId, String taskId) async {
    await _db
        .collection('projects')
        .doc(projectId)
        .collection('tasks')
        .doc(taskId)
        .delete();
  }

  // ==================== COMMENTS ====================
  Stream<List<CommentModel>> getCommentsStream(
    String projectId,
    String taskId,
  ) {
    return _db
        .collection('projects')
        .doc(projectId)
        .collection('tasks')
        .doc(taskId)
        .collection('comments')
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => CommentModel.fromFirestore(doc))
              .toList(),
        );
  }

  Future<void> addComment(
    String projectId,
    String taskId,
    CommentModel comment,
  ) async {
    await _db
        .collection('projects')
        .doc(projectId)
        .collection('tasks')
        .doc(taskId)
        .collection('comments')
        .add(comment.toMap());
  }
}
