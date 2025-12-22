import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // ================= EMAIL SIGN UP =================
  Future<User?> signUp(String email, String password) async {
    try {
      final UserCredential result =
          await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      return result.user;
    } catch (e) {
      return null;
    }
  }

  // ================= EMAIL SIGN IN =================
  Future<User?> signIn(String email, String password) async {
    try {
      final UserCredential result =
          await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return result.user;
    } catch (e) {
      return null;
    }
  }

  // ================= GOOGLE SIGN IN (WEB INTERNAL) =================
  Future<User?> signInWithGoogle() async {
    try {
      final GoogleAuthProvider googleProvider = GoogleAuthProvider();

      googleProvider.setCustomParameters({
        'prompt': 'select_account',
      });

      // 🔥 INTERNAL WEB POPUP LOGIN
      final UserCredential userCredential =
          await _auth.signInWithPopup(googleProvider);

      return userCredential.user;
    } catch (e) {
      return null;
    }
  }

  // ================= SIGN OUT =================
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } catch (e) {
      return;
    }
  }
}
