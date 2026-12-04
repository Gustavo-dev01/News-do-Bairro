import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../core/theme/app_theme.dart';
import '../../models/occurrence.dart';
import '../services/location_service.dart';

/// Mapa real (tiles gratuitos) com pinos das ocorrências e a posição do usuário.
class RealMapView extends StatefulWidget {
  final List<Occurrence> occurrences;
  final Occurrence? selectedOccurrence;
  final ValueChanged<Occurrence>? onSelectOccurrence;
  final double radiusKm;

  const RealMapView({
    super.key,
    required this.occurrences,
    this.selectedOccurrence,
    this.onSelectOccurrence,
    this.radiusKm = 2.0,
  });

  @override
  State<RealMapView> createState() => _RealMapViewState();
}

class _RealMapViewState extends State<RealMapView> {
  final _controller = MapController();
  LatLng? _user;
  bool _locating = false;

  LatLng get _ref => _user ?? LocationService.defaultCenter;

  @override
  void initState() {
    super.initState();
    _locate(silent: true);
  }

  Future<void> _locate({bool silent = false}) async {
    setState(() => _locating = true);
    try {
      final pos = await LocationService.currentPosition();
      if (!mounted) return;
      setState(() => _user = pos);
      _controller.move(pos, 15);
    } catch (e) {
      if (!silent && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString()), backgroundColor: AppColors.error),
        );
      }
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  (Color, IconData) _style(Occurrence o) {
    if (o.status == 'Resolvido') return (AppColors.success, Icons.check_circle_outline);
    if (o.category.contains('Iluminação')) return (AppColors.warning, Icons.lightbulb_outline);
    if (o.category.contains('Limpeza') || o.category.contains('Entulho')) {
      return (AppColors.primary, Icons.delete_sweep);
    }
    if (o.category.contains('Água')) return (const Color(0xFF0284C7), Icons.water_drop);
    return (AppColors.secondary, Icons.warning_rounded);
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        RepaintBoundary(
          child: FlutterMap(
            mapController: _controller,
            options: MapOptions(initialCenter: _ref, initialZoom: 15),
          children: [
            TileLayer(
              urlTemplate: LocationService.tileUrl,
              userAgentPackageName: 'com.bairro.news_do_bairro',
            ),
            if (_user != null)
              CircleLayer(circles: [
                CircleMarker(
                  point: _user!,
                  radius: widget.radiusKm * 1000,
                  useRadiusInMeter: true,
                  color: AppColors.primary.withValues(alpha: 0.06),
                  borderColor: AppColors.primary.withValues(alpha: 0.4),
                  borderStrokeWidth: 1.5,
                ),
              ]),
            MarkerLayer(markers: [
              if (_user != null)
                Marker(
                  point: _user!,
                  width: 24,
                  height: 24,
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF2563EB),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 3),
                      boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 4)],
                    ),
                  ),
                ),
              for (final o in widget.occurrences)
                () {
                  final (color, icon) = _style(o);
                  final selected = widget.selectedOccurrence?.id == o.id;
                  final size = selected ? 46.0 : 38.0;
                  return Marker(
                    point: o.positionAround(_ref),
                    width: size,
                    height: size,
                    alignment: Alignment.topCenter,
                    child: GestureDetector(
                      onTap: () => widget.onSelectOccurrence?.call(o),
                      child: Container(
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: selected ? 3 : 2),
                          boxShadow: const [BoxShadow(color: Colors.black38, blurRadius: 5)],
                        ),
                        child: Icon(icon, color: Colors.white, size: selected ? 24 : 20),
                      ),
                    ),
                  );
                }(),
            ]),
            RichAttributionWidget(
              alignment: AttributionAlignment.bottomLeft,
              attributions: const [TextSourceAttribution(LocationService.attribution)],
            ),
          ],
          ),
        ),
        Positioned(
          right: 16,
          top: 12,
          child: FloatingActionButton.small(
            heroTag: 'map_my_location',
            backgroundColor: Colors.white,
            onPressed: _locating ? null : () => _locate(),
            child: _locating
                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.my_location, color: AppColors.primary),
          ),
        ),
      ],
    );
  }
}
