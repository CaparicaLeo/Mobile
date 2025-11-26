import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Login
  Future<String?> login(String email, String senha) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: senha);
      return null; // null = sucesso
    } on FirebaseAuthException catch (e) {
      return e.code; // erro tratado
    }
  }

  // Registrar usuário
  Future<String?> register(String email, String senha) async {
    try {
      await _auth.createUserWithEmailAndPassword(email: email, password: senha);
      return null;
    } on FirebaseAuthException catch (e) {
      return e.code;
    }
  }

  // Logout
  Future<void> logout() async {
    await _auth.signOut();
  }

  // Checar usuário logado
  Stream<User?> get userStream => _auth.authStateChanges();


}
