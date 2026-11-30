import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import '../services/gps_service.dart';

class GpsController extends ChangeNotifier {
  final GpsService _servico = GpsService();

  LatLng? atual;
  bool carregando = false;
  String erro = '';

  Future<void> buscarLocal() async {
    if (carregando) return;
    carregando = true;
    erro = '';
    notifyListeners();
    atual = await _servico.obterLocal();
    if (atual == null) {
      erro = 'Não foi possível obter a localização. Verifique o GPS e a permissão.';
    }
    carregando = false;
    notifyListeners();
  }
}
