import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../features/workspaces/models/workspace_model.dart';

class WorkspaceService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<List<WorkspaceModel>> getWorkspacesStream(String userId) {
    return _db
        .collection('workspaces')
        .where('memberIds', arrayContains: userId)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => WorkspaceModel.fromFirestore(doc))
              .toList(),
        );
  }

  Future<String> createWorkspace({
    required String name,
    required String ownerId,
    required String ownerEmail,
  }) async {
    final normalizedName = name.trim();
    final normalizedOwnerEmail = ownerEmail.trim().toLowerCase();
    if (normalizedName.isEmpty) {
      throw ArgumentError('Tên workspace không được để trống.');
    }
    if (ownerId.isEmpty) {
      throw ArgumentError('Không xác định được người tạo workspace.');
    }

    final workspace = _db.collection('workspaces').doc();
    await workspace.set({
      'name': normalizedName,
      'ownerId': ownerId,
      'memberIds': [ownerId],
      'memberEmails': [normalizedOwnerEmail],
      'createdAt': Timestamp.now(),
    });
    return workspace.id;
  }

  Future<String> addMemberByEmail({
    required String workspaceId,
    required String email,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    if (normalizedEmail.isEmpty) {
      throw ArgumentError('Vui lòng nhập email thành viên.');
    }

    var users = await _db
        .collection('users')
        .where('email', isEqualTo: normalizedEmail)
        .limit(1)
        .get();

    if (users.docs.isEmpty) {
      users = await _db
          .collection('users')
          .where(
            'email',
            isEqualTo: email.trim(),
          )
          .limit(1)
          .get();
    }

    if (users.docs.isEmpty) {
      final allUsers = await _db.collection('users').get();
      final matches = allUsers.docs.where((doc) {
        final data = doc.data();
        final storedEmail = data['email'];
        return storedEmail is String &&
            storedEmail.trim().toLowerCase() == normalizedEmail;
      }).toList();
      if (matches.isNotEmpty) {
        users = allUsers;
        users = await _db
            .collection('users')
            .where(FieldPath.documentId, isEqualTo: matches.first.id)
            .limit(1)
            .get();
      }
    }

    if (users.docs.isEmpty) {
      throw StateError('Không tìm thấy tài khoản với email này.');
    }

    final userId = users.docs.single.id;
    final workspace = _db.collection('workspaces').doc(workspaceId);
    await workspace.update({
      'memberIds': FieldValue.arrayUnion([userId]),
      'memberEmails': FieldValue.arrayUnion([normalizedEmail]),
    });
    return userId;
  }

  Future<void> removeMemberFromWorkspace({
    required String workspaceId,
    required String memberId,
    required String email,
  }) async {
    final workspace = _db.collection('workspaces').doc(workspaceId);
    final snapshot = await workspace.get();
    if (!snapshot.exists) {
      throw StateError('Workspace không còn tồn tại.');
    }
    if (snapshot.data()?['ownerId'] == memberId) {
      throw StateError('Không thể xóa trưởng nhóm khỏi workspace.');
    }

    await workspace.update({
      'memberIds': FieldValue.arrayRemove([memberId]),
      'memberEmails': FieldValue.arrayRemove([email.trim().toLowerCase()]),
    });
  }

  Future<void> migrateLegacyProjects({
    required String userId,
    required String userEmail,
  }) async {
    final projects = await _db
        .collection('projects')
        .where('ownerId', isEqualTo: userId)
        .get();
    final legacyProjects = projects.docs.where((project) {
      final data = project.data();
      return data['workspaceId'] is! String ||
          (data['workspaceId'] as String).isEmpty;
    }).toList();

    if (legacyProjects.isEmpty) return;

    final personalWorkspace = _db
        .collection('workspaces')
        .doc('personal-$userId');
    final existingWorkspace = await personalWorkspace.get();
    if (!existingWorkspace.exists) {
      await personalWorkspace.set({
        'name': 'Không gian cá nhân',
        'ownerId': userId,
        'memberIds': [userId],
        'memberEmails': [userEmail.trim().toLowerCase()],
        'createdAt': Timestamp.now(),
      });
    }

    for (var start = 0; start < legacyProjects.length; start += 500) {
      final batch = _db.batch();
      final end = (start + 500).clamp(0, legacyProjects.length);
      for (final project in legacyProjects.sublist(start, end)) {
        batch.update(project.reference, {'workspaceId': personalWorkspace.id});
      }
      await batch.commit();
    }
  }
}
