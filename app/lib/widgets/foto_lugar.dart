import 'dart:convert';

import 'package:flutter/material.dart';

/// Mostra a foto de um lugar (data URL em base64 ou endereço http).
class FotoLugar extends StatelessWidget {
  final String foto;
  final double height;
  const FotoLugar({super.key, required this.foto, this.height = 180});

  @override
  Widget build(BuildContext context) {
    final erro = SizedBox(
      height: height,
      child: const Center(child: Icon(Icons.broken_image)),
    );
    if (foto.isEmpty) return erro;
    try {
      return foto.startsWith('data:')
          ? Image.memory(
              base64Decode(foto.split(',').last),
              height: height,
              width: double.infinity,
              fit: BoxFit.cover,
              cacheWidth: 800, // limita o uso de memória
              gaplessPlayback: true,
              errorBuilder: (_, _, _) => erro,
            )
          : Image.network(
              foto,
              height: height,
              width: double.infinity,
              fit: BoxFit.cover,
              cacheWidth: 800,
              errorBuilder: (_, _, _) => erro,
            );
    } catch (_) {
      return erro; // base64 inválido
    }
  }
}
