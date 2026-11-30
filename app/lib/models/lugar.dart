class Lugar {
  final String id;
  final String nome;
  final String descricao;
  final double lat;
  final double lng;

  /// data URL (base64) ou endereço http da primeira foto da galeria.
  final String foto;

  const Lugar({
    required this.id,
    required this.nome,
    required this.descricao,
    required this.lat,
    required this.lng,
    required this.foto,
  });

  /// Converte o JSON da API (Lugar + galeria).
  factory Lugar.fromApi(Map<String, dynamic> j) {
    final galeria = (j['galeria'] as List?) ?? const [];
    return Lugar(
      id: j['id'].toString(),
      nome: j['nome'] as String,
      descricao: j['descricao'] as String,
      lat: (j['latitude'] as num?)?.toDouble() ?? 0,
      lng: (j['longitude'] as num?)?.toDouble() ?? 0,
      foto: galeria.isEmpty ? '' : (galeria.first['urlFoto'] as String),
    );
  }
}
