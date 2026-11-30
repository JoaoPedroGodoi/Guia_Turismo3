import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

class GpsService {
  Future<LatLng?> obterLocal() async {
    try {
      // verifica se o serviço de localização está ativado
      if (!await Geolocator.isLocationServiceEnabled()) return null;
      // verifica/pede permissão para acessar a localização
      LocationPermission permissao = await Geolocator.checkPermission();
      if (permissao == LocationPermission.denied) {
        permissao = await Geolocator.requestPermission();
      }
      if (permissao == LocationPermission.denied ||
          permissao == LocationPermission.deniedForever) {
        return null;
      }
      final posicao = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          timeLimit: Duration(seconds: 15), // evita ficar travado sem sinal
        ),
      );
      return LatLng(posicao.latitude, posicao.longitude);
    } catch (_) {
      return null;
    }
  }
}
