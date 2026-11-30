import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../controllers/lugar_controller.dart';

class MapaScreen extends StatelessWidget {
  const MapaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final lugares = context.watch<LugarController>().lugares;
    final centro = lugares.isEmpty
        ? const LatLng(-23.55, -46.63) // São Paulo, quando não há locais
        : LatLng(lugares.last.lat, lugares.last.lng);
    return Scaffold(
      appBar: AppBar(title: const Text('Mapa')),
      body: FlutterMap(
        options: MapOptions(initialCenter: centro, initialZoom: 14),
        children: [
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'com.example.gps',
          ),
          MarkerLayer(
            markers: lugares
                .map(
                  (l) => Marker(
                    point: LatLng(l.lat, l.lng),
                    width: 40,
                    height: 40,
                    child: Tooltip(
                      message: l.nome,
                      triggerMode: TooltipTriggerMode.tap,
                      child: const Icon(Icons.location_on,
                          color: Colors.red, size: 40),
                    ),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}
