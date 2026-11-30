import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../services/auth_service.dart';

class AuthController extends ChangeNotifier {
  final AuthService _servico = AuthService();
  late final StreamSubscription<User?> _sub;

  User? usuario;
  bool iniciando = true; // true até o Firebase dizer se há sessão salva
  bool carregando = false;
  String erro = '';

  AuthController() {
    _sub = _servico.usuario.listen(
      (u) {
        usuario = u;
        iniciando = false;
        notifyListeners();
      },
      onError: (_) {
        iniciando = false;
        notifyListeners();
      },
    );
  }

  Future<void> entrar() async {
    if (carregando) return; // ignora toques repetidos
    carregando = true;
    erro = '';
    notifyListeners();
    try {
      await _servico.entrarComGoogle();
    } catch (_) {
      erro = 'Não foi possível entrar com o Google. Tente novamente.';
    }
    carregando = false;
    notifyListeners();
  }

  Future<void> sair() async {
    try {
      await _servico.sair();
    } catch (_) {
      erro = 'Erro ao sair. Tente novamente.';
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}
