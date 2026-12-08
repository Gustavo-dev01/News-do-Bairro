import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import '../../../core/state/app_state.dart';
import '../../../core/theme/app_theme.dart';
import '../../../models/occurrence.dart';
import '../../../shared/services/location_service.dart';
import '../../../shared/widgets/mobile_container.dart';

class OccurrenceRouteScreen extends StatefulWidget {
  final String occurrenceId;
  final AppState appState;

  const OccurrenceRouteScreen({
    super.key,
    required this.occurrenceId,
    required this.appState,
  });

  @override
  State<OccurrenceRouteScreen> createState() => _OccurrenceRouteScreenState();
}

class _OccurrenceRouteScreenState extends State<OccurrenceRouteScreen> {
  final _mapController = MapController();
  bool _isCarMode = false;
  bool _isNavigating = false;
  bool _loadingRoute = true;

  LatLng? _userPos;
  RouteInfo? _walkRoute;
  RouteInfo? _carRoute;
  StreamSubscription<Position>? _positionSub;

  Occurrence get _occ => widget.appState.occurrences.firstWhere(
        (o) => o.id == widget.occurrenceId,
        orElse: () => widget.appState.occurrences.first,
      );

  LatLng get _origin => _userPos ?? LocationService.defaultCenter;
  LatLng get _destination => _occ.positionAround(_origin);
  RouteInfo? get _activeRoute => _isCarMode ? _carRoute : _walkRoute;

  @override
  void initState() {
    super.initState();
    _initLocationAndRoutes();
  }

  @override
  void dispose() {
    _positionSub?.cancel();
    _mapController.dispose();
    super.dispose();
  }

  Future<void> _initLocationAndRoutes() async {
    setState(() => _loadingRoute = true);
    try {
      final pos = await LocationService.currentPosition();
      if (!mounted) return;
      _userPos = pos;
    } catch (_) {
      // Usa centro padrão caso o GPS não esteja disponível
    }
    await _loadRoutes();
  }

  Future<void> _loadRoutes() async {
    final origin = _origin;
    final dest = _destination;
    final results = await Future.wait([
      LocationService.fetchRoute(origin, dest, driving: false),
      LocationService.fetchRoute(origin, dest, driving: true),
    ]);
    if (!mounted) return;
    setState(() {
      _walkRoute = results[0];
      _carRoute = results[1];
      _loadingRoute = false;
    });
    _fitRouteBounds();
  }

  void _fitRouteBounds() {
    final points = _activeRoute?.points ?? [_origin, _destination];
    if (points.length < 2) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      try {
        final bounds = LatLngBounds.fromPoints(points);
        _mapController.fitCamera(
          CameraFit.bounds(
            bounds: bounds,
            padding: const EdgeInsets.fromLTRB(48, 80, 48, 220),
          ),
        );
      } catch (_) {}
    });
  }

  Future<void> _centerOnUser() async {
    try {
      final pos = await LocationService.currentPosition();
      if (!mounted) return;
      setState(() => _userPos = pos);
      _mapController.move(pos, 16);
      await _loadRoutes();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Posição GPS atualizada e centralizada!'),
          backgroundColor: AppColors.primary,
          duration: Duration(seconds: 1),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()), backgroundColor: AppColors.error),
      );
    }
  }

  Future<void> _toggleNavigation() async {
    if (_isNavigating) {
      await _positionSub?.cancel();
      _positionSub = null;
      if (!mounted) return;
      setState(() => _isNavigating = false);
      _fitRouteBounds();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Navegação pausada.'), backgroundColor: AppColors.primary),
      );
      return;
    }

    setState(() => _isNavigating = true);
    _mapController.move(_origin, 17);

    try {
      final permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.always || permission == LocationPermission.whileInUse) {
        _positionSub = Geolocator.getPositionStream(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
            distanceFilter: 10,
          ),
        ).listen((pos) {
          if (!mounted) return;
          final next = LatLng(pos.latitude, pos.longitude);
          setState(() => _userPos = next);
          if (_isNavigating) {
            _mapController.move(next, 17);
          }
        });
      }
    } catch (_) {}

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Navegação GPS iniciada!'),
        backgroundColor: AppColors.primary,
      ),
    );
  }

  String _tabSummary(RouteInfo? info, String fallbackLabel) {
    if (info == null) return fallbackLabel;
    return '${info.durationMinutes} min • ${info.distanceLabel}';
  }

  @override
  Widget build(BuildContext context) {
    final occ = _occ;
    final active = _activeRoute;
    final routeColor = _isCarMode ? AppColors.primary : AppColors.secondary;
    final routePoints = active?.points ?? [_origin, _destination];

    return MobileContainer(
      fullWidth: true,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
            onPressed: () => context.pop(),
          ),
          centerTitle: true,
          title: Column(
            children: [
              const Text(
                'Rota até o Local',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.primary),
              ),
              Text(
                occ.address,
                style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.my_location, color: AppColors.primary),
              tooltip: 'Centralizar GPS',
              onPressed: _centerOnUser,
            ),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(48),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.outline),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          setState(() => _isCarMode = false);
                          if (!_isNavigating) _fitRouteBounds();
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          decoration: BoxDecoration(
                            color: !_isCarMode ? Colors.white : Colors.transparent,
                            borderRadius: BorderRadius.circular(8),
                            boxShadow: !_isCarMode
                                ? const [BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 1))]
                                : null,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.directions_walk,
                                size: 16,
                                color: !_isCarMode ? AppColors.secondary : AppColors.textSecondary,
                              ),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  'A pé (${_tabSummary(_walkRoute, '...')})',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: !_isCarMode ? AppColors.secondary : AppColors.textSecondary,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          setState(() => _isCarMode = true);
                          if (!_isNavigating) _fitRouteBounds();
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          decoration: BoxDecoration(
                            color: _isCarMode ? Colors.white : Colors.transparent,
                            borderRadius: BorderRadius.circular(8),
                            boxShadow: _isCarMode
                                ? const [BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 1))]
                                : null,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.directions_car,
                                size: 16,
                                color: _isCarMode ? AppColors.primary : AppColors.textSecondary,
                              ),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  'Carro (${_tabSummary(_carRoute, '...')})',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: _isCarMode ? AppColors.primary : AppColors.textSecondary,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        body: Stack(
          children: [
            RepaintBoundary(
              child: FlutterMap(
                mapController: _mapController,
                options: MapOptions(initialCenter: _origin, initialZoom: 15),
              children: [
                TileLayer(
                  urlTemplate: LocationService.tileUrl,
                  userAgentPackageName: 'com.bairro.news_do_bairro',
                ),
                PolylineLayer(
                  polylines: [
                    Polyline(
                      points: routePoints,
                      strokeWidth: 7,
                      color: Colors.white,
                    ),
                    Polyline(
                      points: routePoints,
                      strokeWidth: 4.5,
                      color: routeColor,
                    ),
                  ],
                ),
                MarkerLayer(
                  markers: [
                    Marker(
                      point: _origin,
                      width: 26,
                      height: 26,
                      child: Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFF2563EB),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 3),
                          boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 4)],
                        ),
                      ),
                    ),
                    Marker(
                      point: _destination,
                      width: 42,
                      height: 42,
                      alignment: Alignment.topCenter,
                      child: Container(
                        decoration: BoxDecoration(
                          color: routeColor,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2.5),
                          boxShadow: const [BoxShadow(color: Colors.black38, blurRadius: 6)],
                        ),
                        child: const Icon(Icons.location_on, color: Colors.white, size: 22),
                      ),
                    ),
                  ],
                ),
                const RichAttributionWidget(
                  alignment: AttributionAlignment.bottomLeft,
                  attributions: [TextSourceAttribution(LocationService.attribution)],
                ),
              ],
              ),
            ),

            if (_loadingRoute)
              const Positioned(
                top: 12,
                left: 0,
                right: 0,
                child: Center(
                  child: Card(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2)),
                          SizedBox(width: 8),
                          Text('Calculando melhor rota...', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

            if (_isNavigating && active != null)
              Positioned(
                top: 12,
                left: 16,
                right: 16,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: const [BoxShadow(color: Colors.black38, blurRadius: 10)],
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.navigation, color: Colors.white, size: 22),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              active.nextInstruction,
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13),
                            ),
                            Text(
                              'Destino: ${occ.address}',
                              style: const TextStyle(color: Colors.white70, fontSize: 11),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        icon: const Icon(Icons.close, color: Colors.white, size: 18),
                        onPressed: _toggleNavigation,
                      ),
                    ],
                  ),
                ),
              ),

            Positioned(
              left: 16,
              right: 16,
              bottom: 16,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.outline),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 16,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: routeColor.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            _isCarMode ? Icons.directions_car : Icons.directions_walk,
                            color: routeColor,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _tabSummary(active, 'Calculando...'),
                                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.primary),
                              ),
                              Text(
                                'Destino: ${occ.title}',
                                style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        if (active?.isEstimated == true)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceVariant,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text(
                              'Estimada',
                              style: TextStyle(fontSize: 10, color: AppColors.textSecondary, fontWeight: FontWeight.w600),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Divider(height: 1),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        const Icon(Icons.straight, size: 18, color: AppColors.primary),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            active?.nextInstruction ?? 'Traçando caminho até ${occ.address}...',
                            style: const TextStyle(fontSize: 12, color: AppColors.textPrimary, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      height: 46,
                      child: FilledButton.icon(
                        onPressed: _toggleNavigation,
                        style: FilledButton.styleFrom(
                          backgroundColor: routeColor,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        icon: Icon(_isNavigating ? Icons.pause : Icons.navigation, size: 18),
                        label: Text(
                          _isNavigating ? 'Pausar Navegação' : 'Iniciar Navegação',
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
