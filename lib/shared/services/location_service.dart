import 'dart:convert';
import 'dart:io';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

class LocationResult {
  final LatLng position;
  final String address;
  const LocationResult(this.position, this.address);
}

class RouteInfo {
  final List<LatLng> points;
  final double distanceMeters;
  final int durationMinutes;
  final String nextInstruction;
  final bool isEstimated;

  const RouteInfo({
    required this.points,
    required this.distanceMeters,
    required this.durationMinutes,
    required this.nextInstruction,
    this.isEstimated = false,
  });

  String get distanceLabel {
    if (distanceMeters < 1000) {
      return '${distanceMeters.round()} m';
    }
    return '${(distanceMeters / 1000).toStringAsFixed(1)} km';
  }
}

class LocationException implements Exception {
  final String message;
  const LocationException(this.message);
  @override
  String toString() => message;
}

/// Serviço de localização gratuito: GPS do aparelho (geolocator) e
/// geocodificação reversa pelo serviço nativo do sistema (geocoding).
class LocationService {
  /// Ponto inicial padrão do mapa (centro de São Paulo) quando não há GPS.
  static const LatLng defaultCenter = LatLng(-23.5505, -46.6333);

  /// Mapa gratuito OpenStreetMap padrão, sem chave de API.
  static const String tileUrl = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
  static const List<String> tileSubdomains = [];
  static const String attribution = '© OpenStreetMap contributors';

  static Future<LatLng> currentPosition() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const LocationException('GPS desativado. Ative a localização do aparelho.');
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied) {
      throw const LocationException('Permissão de localização negada.');
    }
    if (permission == LocationPermission.deniedForever) {
      throw const LocationException('Permissão bloqueada. Libere a localização nas configurações do app.');
    }
    final pos = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
    ).timeout(const Duration(seconds: 15));
    return LatLng(pos.latitude, pos.longitude);
  }

  static String coordsLabel(LatLng p) =>
      '${p.latitude.toStringAsFixed(5)}, ${p.longitude.toStringAsFixed(5)}';

  /// Converte coordenadas em endereço legível; se falhar, devolve as coordenadas.
  static Future<String> addressFor(LatLng p) async {
    try {
      final places = await Geocoding().placemarkFromCoordinates(p.latitude, p.longitude);
      if (places.isNotEmpty) {
        final m = places.first;
        final street = [m.thoroughfare, m.subThoroughfare]
            .where((e) => e != null && e.isNotEmpty)
            .join(', ');
        final parts = [
          street,
          m.subLocality,
          m.locality,
        ].where((e) => e != null && e.isNotEmpty).toList();
        if (parts.isNotEmpty) return parts.join(' - ');
      }
    } catch (_) {}
    return 'Local marcado (${coordsLabel(p)})';
  }

  /// Calcula rota real pelas ruas usando OSRM gratuito (OpenStreetMap).
  /// Caso o servidor esteja indisponível, retorna linha reta estimada com distância real.
  static Future<RouteInfo> fetchRoute(
    LatLng origin,
    LatLng destination, {
    required bool driving,
  }) async {
    final fallbackDist = const Distance().as(LengthUnit.Meter, origin, destination);
    final profile = driving ? 'driving' : 'foot';
    final url = Uri.parse(
      'https://router.project-osrm.org/route/v1/$profile/'
      '${origin.longitude},${origin.latitude};'
      '${destination.longitude},${destination.latitude}'
      '?overview=full&geometries=geojson&steps=true',
    );

    try {
      final client = HttpClient()..connectionTimeout = const Duration(seconds: 6);
      try {
        final req = await client.getUrl(url).timeout(const Duration(seconds: 6));
        req.headers.set(HttpHeaders.userAgentHeader, 'com.bairro.news_do_bairro');
        final res = await req.close().timeout(const Duration(seconds: 6));
        if (res.statusCode == 200) {
          final body = await res.transform(utf8.decoder).join();
          final data = jsonDecode(body) as Map<String, dynamic>;
          final routes = data['routes'] as List<dynamic>?;
          if (routes != null && routes.isNotEmpty) {
            final route = routes.first as Map<String, dynamic>;
            final geometry = route['geometry'] as Map<String, dynamic>?;
            final coords = geometry?['coordinates'] as List<dynamic>? ?? const [];
            final points = coords
                .map((c) => LatLng((c[1] as num).toDouble(), (c[0] as num).toDouble()))
                .toList();

            if (points.length >= 2) {
              final dist = (route['distance'] as num?)?.toDouble() ?? fallbackDist;
              final osrmDurationSec = (route['duration'] as num?)?.toDouble();
              final minutes = driving
                  ? ((osrmDurationSec != null && osrmDurationSec > 0)
                      ? (osrmDurationSec / 60).ceil()
                      : (dist / 500).ceil())
                  : (dist / 80).ceil();

              final instruction = _extractInstruction(route, dist);
              return RouteInfo(
                points: points,
                distanceMeters: dist,
                durationMinutes: minutes < 1 ? 1 : minutes,
                nextInstruction: instruction,
              );
            }
          }
        }
      } finally {
        client.close();
      }
    } catch (_) {}

    final minutes = driving ? (fallbackDist / 500).ceil() : (fallbackDist / 80).ceil();
    return RouteInfo(
      points: [origin, destination],
      distanceMeters: fallbackDist,
      durationMinutes: minutes < 1 ? 1 : minutes,
      nextInstruction: 'Siga em direção ao local marcado no mapa',
      isEstimated: true,
    );
  }

  static String _extractInstruction(Map<String, dynamic> route, double totalDist) {
    try {
      final legs = route['legs'] as List<dynamic>?;
      if (legs != null && legs.isNotEmpty) {
        final steps = (legs.first as Map<String, dynamic>)['steps'] as List<dynamic>?;
        if (steps != null && steps.isNotEmpty) {
          final step = steps.length > 1 ? steps[1] as Map<String, dynamic> : steps.first as Map<String, dynamic>;
          final maneuver = step['maneuver'] as Map<String, dynamic>?;
          final modifier = maneuver?['modifier'] as String?;
          final name = (step['name'] as String?)?.trim() ?? '';
          final stepDist = (step['distance'] as num?)?.round() ?? totalDist.round();
          final dir = switch (modifier) {
            'left' || 'sharp left' || 'slight left' => 'vire à esquerda',
            'right' || 'sharp right' || 'slight right' => 'vire à direita',
            'uturn' => 'faça o retorno',
            _ => 'siga em frente',
          };
          final via = name.isNotEmpty ? ' na $name' : '';
          return 'Em ${stepDist}m, $dir$via';
        }
      }
    } catch (_) {}
    return 'Siga pela rota destacada até o destino';
  }
}
