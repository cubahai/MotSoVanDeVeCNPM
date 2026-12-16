import 'package:cloud_firestore/cloud_firestore.dart';

class CommentModel {
  final String id;
  final String content;
  final String authorEmail;
  final DateTime createdAt;

  CommentModel({
    required this.id,
    required this.content,
    required this.authorEmail,
    required this.createdAt,
  });

  factory CommentModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return CommentModel(
      id: doc.id,
      content: data['content'] ?? '',
      authorEmail: data['authorEmail'] ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'content': content,
      'authorEmail': authorEmail,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}