import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'auth_service.dart';

/// Erro com mensagem pronta para mostrar ao usuário.
class ApiException implements Exception {
  final String mensagem;
  const ApiException(this.mensagem);
  @override
  String toString() => mensagem;
}

/// Cliente HTTP da API (Guia_Turismo3). Cuida de:
/// 1. trocar o token do Firebase pelo JWT da API (POST /login/google);
/// 2. mandar o JWT em toda requisição e renová-lo se expirar (401).
class ApiService {
  // Troque com: flutter run --dart-define=API_URL=http://192.168.0.10:3000
  static const _urlConfigurada = String.fromEnvironment('API_URL');
  static const _limite = Duration(seconds: 20);

  /// 10.0.2.2 é o "localhost do computador" visto de dentro do emulador Android.
  static String get baseUrl {
    if (_urlConfigurada.isNotEmpty) return _urlConfigurada;
    return defaultTargetPlatform == TargetPlatform.android
        ? 'http://10.0.2.2:3000'
        : 'http://localhost:3000';
  }

  final AuthService _auth = AuthService();
  String? _token;
  String? _uid; // dono do token em cache (muda quando troca de conta)

  Future<String> _obterToken() async {
    final uid = _auth.uid;
    if (_token != null && _uid == uid) return _token!;

    final idToken = await _auth.idToken();
    if (idToken == null) throw const ApiException('Usuário não está logado.');

    final resposta = await http
        .post(
          Uri.parse('$baseUrl/login/google'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'idToken': idToken}),
        )
        .timeout(_limite);
    final dados = _ler(resposta)['data'] as Map<String, dynamic>;
    _uid = uid;
    return _token = dados['token'] as String;
  }

  /// Faz a requisição autenticada e devolve o JSON de resposta.
  Future<Map<String, dynamic>> requisitar(
    String metodo,
    String caminho, {
    Map<String, dynamic>? corpo,
  }) async {
    try {
      for (var tentativa = 0;; tentativa++) {
        final req = http.Request(metodo, Uri.parse('$baseUrl$caminho'))
          ..headers['Authorization'] = 'Bearer ${await _obterToken()}'
          ..headers['Content-Type'] = 'application/json';
        if (corpo != null) req.body = jsonEncode(corpo);

        final resposta =
            await http.Response.fromStream(await req.send().timeout(_limite));
        if (resposta.statusCode == 401 && tentativa == 0) {
          _token = null; // JWT expirou: pega outro e tenta uma vez mais
          continue;
        }
        return _ler(resposta);
      }
    } on ApiException {
      rethrow;
    } catch (_) {
      // sem rede, servidor desligado, timeout...
      throw const ApiException('Não foi possível falar com o servidor.');
    }
  }

  Map<String, dynamic> _ler(http.Response resposta) {
    Map<String, dynamic> corpo;
    try {
      corpo = jsonDecode(utf8.decode(resposta.bodyBytes)) as Map<String, dynamic>;
    } catch (_) {
      corpo = {};
    }
    if (resposta.statusCode >= 400) {
      throw ApiException(
          corpo['message'] as String? ?? 'Erro ${resposta.statusCode} no servidor.');
    }
    return corpo;
  }
}
