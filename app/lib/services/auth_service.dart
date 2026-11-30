import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// Fala só com Firebase Auth + Google. Nenhuma tela conhece esses pacotes.
class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  bool _googleIniciado = false;

  /// Emite o usuário atual. O Firebase guarda a sessão no aparelho, então
  /// ao reabrir o app o primeiro evento já vem com o usuário logado.
  Stream<User?> get usuario => _auth.authStateChanges();

  String? get uid => _auth.currentUser?.uid;

  /// Token do Firebase, que a API troca pelo JWT dela (POST /login/google).
  Future<String?> idToken() async => await _auth.currentUser?.getIdToken();

  /// Retorna false se o usuário cancelou a escolha da conta.
  Future<bool> entrarComGoogle() async {
    try {
      if (!_googleIniciado) {
        await GoogleSignIn.instance.initialize();
        _googleIniciado = true;
      }
      final conta = await GoogleSignIn.instance.authenticate();
      final credencial = GoogleAuthProvider.credential(
        idToken: conta.authentication.idToken,
      );
      await _auth.signInWithCredential(credencial);
      return true;
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) return false;
      rethrow;
    }
  }

  Future<void> sair() async {
    try {
      await GoogleSignIn.instance.signOut();
    } finally {
      // Mesmo que o Google falhe, a sessão do Firebase é encerrada.
      await _auth.signOut();
    }
  }
}
