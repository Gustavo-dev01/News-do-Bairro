import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../core/theme/app_theme.dart';
import '../services/location_service.dart';

/// Mapa gratuito (OpenStreetMap) para escolher o local exato da ocorrência.
/// O usuário move o mapa; o pino fica fixo no centro.
class LocationPickerScreen extends StatefulWidget {
  final LatLng? initial;
  const LocationPickerScreen({super.key, this.initial});

  @override
  State<LocationPickerScreen> createState() => _LocationPickerScreenState();
}

class _LocationPickerScreenState extends State<LocationPickerScreen> {
  final _mapController = MapController();
  late LatLng _center = widget.initial ?? LocationService.defaultCenter;
  bool _locating = false;
  bool _confirming = false;
  bool _mapReady = false;
  bool _listenerAttached = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_listenerAttached) return;
    _listenerAttached = true;

    final anim = ModalRoute.of(context)?.animation;
    if (anim == null || anim.status == AnimationStatus.completed) {
      _activateMap();
    } else {
      void onStatus(AnimationStatus status) {
        if (status == AnimationStatus.completed) {
          anim.removeStatusListener(onStatus);
          _activateMap();
        }
      }

      anim.addStatusListener(onStatus);
    }
  }

  void _activateMap() {
    if (!mounted || _mapReady) return;
    setState(() => _mapReady = true);
    if (widget.initial == null) {
      _goToMyLocation(silent: true);
    }
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  Future<void> _goToMyLocation({bool silent = false}) async {
    setState(() => _locating = true);
    try {
      final pos = await LocationService.currentPosition();
      _mapController.move(pos, 17);
      if (mounted) setState(() => _center = pos);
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

  Future<void> _confirm() async {
    setState(() => _confirming = true);
    final address = await LocationService.addressFor(_center);
    if (!mounted) return;
    Navigator.of(context).pop(LocationResult(_center, address));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 1,
        centerTitle: true,
        title: const Text(
          'Escolher local no mapa',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.primary),
        ),
      ),
      body: Stack(
        children: [
          if (_mapReady)
            RepaintBoundary(
              child: FlutterMap(
                mapController: _mapController,
                options: MapOptions(
                  initialCenter: _center,
                  initialZoom: 16,
                  onPositionChanged: (camera, _) => _center = camera.center,
                ),
                children: [
                  TileLayer(
                    urlTemplate: LocationService.tileUrl,
                    userAgentPackageName: 'com.bairro.news_do_bairro',
                  ),
                  RichAttributionWidget(
                    attributions: [TextSourceAttribution(LocationService.attribution)],
                  ),
                ],
              ),
            )
          else
            const ColoredBox(
              color: Color(0xFFF1F5F9),
              child: Center(
                child: CircularProgressIndicator(strokeWidth: 2.5),
              ),
            ),
          // Pino fixo no centro (a ponta fica sobre o ponto escolhido)
          const IgnorePointer(
            child: Center(
              child: Padding(
                padding: EdgeInsets.only(bottom: 40),
                child: Icon(Icons.location_on, size: 48, color: AppColors.secondary),
              ),
            ),
          ),
          Positioned(
            right: 16,
            bottom: 16,
            child: FloatingActionButton.small(
              heroTag: 'my_location',
              backgroundColor: Colors.white,
              onPressed: _locating ? null : () => _goToMyLocation(),
              child: _locating
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.my_location, color: AppColors.primary),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(top: BorderSide(color: AppColors.outline)),
          ),
          child: SizedBox(
            height: 48,
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _confirming ? null : _confirm,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.secondary,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              icon: const Icon(Icons.check, size: 18),
              label: Text(
                _confirming ? 'Buscando endereço...' : 'Confirmar este local',
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
