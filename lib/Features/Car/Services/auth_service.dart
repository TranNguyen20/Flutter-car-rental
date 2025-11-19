import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  static User? get currentUser => _auth.currentUser;

  static bool get isGuest =>
      currentUser != null && currentUser!.isAnonymous;

  /// Gọi khi khởi động app:
  /// nếu chưa có user thì login ẩn danh (guest)
  static Future<void> ensureGuest() async {
    if (_auth.currentUser == null) {
      await _auth.signInAnonymously();
    }
  }

  static Stream<User?> authStateChanges() => _auth.authStateChanges();

  static Future<UserCredential> loginWithEmail({
    required String email,
    required String password,
  }) async {
    return await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  static Future<UserCredential> registerWithEmail({
    required String email,
    required String password,
  }) async {
    return await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  static Future<void> logout() async {
    await _auth.signOut();
    // Sau khi logout, tạo lại guest
    await ensureGuest();
  }
}
