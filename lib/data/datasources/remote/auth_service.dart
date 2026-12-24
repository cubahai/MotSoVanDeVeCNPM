import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Luồng lắng nghe trạng thái đăng nhập (dùng trong main.dart)
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Lấy thông tin người dùng hiện tại
  User? get currentUser => _auth.currentUser;

  /// Đăng nhập bằng Email & Mật khẩu
  Future<UserCredential> signIn(String email, String password) async {
    return await _auth.signInWithEmailAndPassword(
      email: email.trim().toLowerCase(),
      password: password.trim(),
    );
  }

  /// Đăng ký tài khoản mới kèm Họ tên và Địa chỉ
  Future<UserCredential> signUp({
    required String email,
    required String password,
    required String fullName,
    required String address,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final credential = await _auth.createUserWithEmailAndPassword(
      email: normalizedEmail,
      password: password.trim(),
    );

    final user = credential.user;
    if (user != null) {
      // 1. Cập nhật tên hiển thị ngay trên Firebase Auth
      await user.updateDisplayName(fullName.trim());

      // 2. Lưu đầy đủ hồ sơ người dùng vào collection 'users' trên Firestore
      await _db.collection('users').doc(user.uid).set({
        'uid': user.uid,
        'email': normalizedEmail,
        'fullName': fullName.trim(),
        'address': address.trim(),
        'createdAt': Timestamp.now(),
      });
    }

    return credential;
  }

  /// Đăng xuất
  Future<void> signOut() async {
    await _auth.signOut();
  }
}