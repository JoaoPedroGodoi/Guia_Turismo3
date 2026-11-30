import 'dart:convert';
import 'dart:typed_data';

import '../models/lugar.dart';
import 'api_service.dart';

/// Lugares do usuário logado, guardados na API.
class LugarService {
  final ApiService _api = ApiService();

  Future<List<Lugar>> listar() async {
    final r = await _api.requisitar('GET', '/meus-lugares');
    return (r['data'] as List)
        .map((e) => Lugar.fromApi(e as Map<String, dynamic>))
        .toList();
  }

  Future<Lugar> criar({
    required String nome,
    required String descricao,
    required Uint8List foto,
    required double lat,
    required double lng,
  }) async {
    // ponytail: foto vai em base64 no próprio JSON (a API guarda no campo urlFoto).
    // Trocar por upload em storage (Supabase/Firebase) se as fotos ficarem pesadas.
    final r = await _api.requisitar('POST', '/lugares', corpo: {
      'nome': nome,
      'descricao': descricao,
      'latitude': lat,
      'longitude': lng,
      'urlFoto': 'data:image/jpeg;base64,${base64Encode(foto)}',
    });
    return Lugar.fromApi(r['data'] as Map<String, dynamic>);
  }

  Future<void> remover(String id) => _api.requisitar('DELETE', '/lugares/$id');
}
