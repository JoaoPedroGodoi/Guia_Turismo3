import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';

import '../models/lugar.dart';
import '../services/api_service.dart';
import '../services/lugar_service.dart';

class LugarController extends ChangeNotifier {
  final LugarService _servico = LugarService();

  List<Lugar> lugares = [];
  bool carregando = false;
  String erro = '';

  String _mensagem(Object e, String padrao) =>
      e is ApiException ? e.mensagem : padrao;

  Future<void> carregar() async {
    lugares = []; // não mostra os lugares de outra conta enquanto carrega
    carregando = true;
    erro = '';
    notifyListeners();
    try {
      lugares = await _servico.listar();
    } catch (e) {
      erro = _mensagem(e, 'Erro ao carregar os lugares.');
    }
    carregando = false;
    notifyListeners();
  }

  /// Retorna true se salvou.
  Future<bool> adicionar({
    required String nome,
    required String descricao,
    required Uint8List foto,
    required LatLng posicao,
  }) async {
    try {
      final novo = await _servico.criar(
        nome: nome,
        descricao: descricao,
        foto: foto,
        lat: posicao.latitude,
        lng: posicao.longitude,
      );
      lugares = [novo, ...lugares];
      erro = '';
      notifyListeners();
      return true;
    } catch (e) {
      erro = _mensagem(e, 'Erro ao salvar o lugar.');
      notifyListeners();
      return false;
    }
  }

  Future<void> remover(Lugar lugar) async {
    try {
      await _servico.remover(lugar.id);
      lugares = lugares.where((l) => l.id != lugar.id).toList();
      erro = '';
    } catch (e) {
      erro = _mensagem(e, 'Erro ao remover o lugar.');
    }
    notifyListeners();
  }
}
