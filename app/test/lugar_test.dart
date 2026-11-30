import 'package:flutter_test/flutter_test.dart';
import 'package:gps/models/lugar.dart';

void main() {
  test('Lugar.fromApi lê o JSON da API com galeria', () {
    final l = Lugar.fromApi({
      'id': 7,
      'nome': 'Praça',
      'descricao': 'd',
      'latitude': -23.5,
      'longitude': -46.6,
      'galeria': [
        {'id': 1, 'urlFoto': 'data:image/jpeg;base64,AAAA'},
      ],
    });
    expect([l.id, l.nome, l.lat, l.lng, l.foto],
        ['7', 'Praça', -23.5, -46.6, 'data:image/jpeg;base64,AAAA']);
  });

  test('Lugar.fromApi aceita lugar sem foto nem coordenadas', () {
    final l = Lugar.fromApi({'id': 1, 'nome': 'n', 'descricao': 'd', 'galeria': []});
    expect([l.foto, l.lat, l.lng], ['', 0.0, 0.0]);
  });
}
