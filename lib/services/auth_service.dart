
import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Memantau status login pengguna
 Stream<User?> get authStateChanges => _auth.userChanges();

  // Registrasi akun baru
  Future<UserCredential> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    final user = credential.user;

    if (user != null) {
      await user.updateDisplayName(name.trim());

      // Muat ulang data pengguna dari Firebase.
      await user.reload();

      // Ambil objek pengguna terbaru.
      final updatedUser = _auth.currentUser;

      if (updatedUser == null || updatedUser.displayName == null) {
        throw Exception('Nama pengguna gagal disimpan ke Firebase.');
      }
    }

    return credential;
  }

  // Login pengguna
  Future<UserCredential> login({
    required String email,
    required String password,
  }) async {
    return await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  // Logout pengguna
  Future<void> logout() async {
    await _auth.signOut();
  }
}