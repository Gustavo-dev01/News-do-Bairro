import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../models/occurrence.dart';

class InteractiveMapView extends StatelessWidget {
  final List<Occurrence> occurrences;
  final Occurrence? selectedOccurrence;
  final Function(Occurrence)? onSelectOccurrence;
  final bool showRoute;
  final bool isDrivingMode;
  final double radiusKm;
  final String? filterCategory;

  const InteractiveMapView({
    super.key,
    required this.occurrences,
    this.selectedOccurrence,
    this.onSelectOccurrence,
    this.showRoute = false,
    this.isDrivingMode = false,
    this.radiusKm = 2.0,
    this.filterCategory,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final height = constraints.maxHeight;

        return Stack(
          children: [
            // Custom Painted Map Canvas
            CustomPaint(
              size: Size(width, height),
              painter: _MapCanvasPainter(
                showRoute: showRoute,
                isDrivingMode: isDrivingMode,
                radiusKm: radiusKm,
              ),
            ),

            // User GPS Location (Blue dot with pulse)
            Positioned(
              left: width * 0.45 - 12,
              top: height * 0.58 - 12,
              child: const _GpsUserMarker(),
            ),

            // Pins for each occurrence
            for (var occ in occurrences)
              if (filterCategory == null ||
                  filterCategory == 'Todos' ||
                  occ.category.toLowerCase().contains(filterCategory!.toLowerCase()))
                Positioned(
                  left: (width * occ.mapX) - 22,
                  top: (height * occ.mapY) - 44,
                  child: GestureDetector(
                    onTap: () => onSelectOccurrence?.call(occ),
                    child: _MapPin(
                      occurrence: occ,
                      isSelected: selectedOccurrence?.id == occ.id,
                    ),
                  ),
                ),
          ],
        );
      },
    );
  }
}

class _GpsUserMarker extends StatefulWidget {
  const _GpsUserMarker();

  @override
  State<_GpsUserMarker> createState() => _GpsUserMarkerState();
}

class _GpsUserMarkerState extends State<_GpsUserMarker>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 32 + (_controller.value * 16),
              height: 32 + (_controller.value * 16),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.blue.withValues(alpha: 0.3 * (1.0 - _controller.value)),
              ),
            ),
            Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                color: const Color(0xFF2563EB),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2.5),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 4,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _MapPin extends StatelessWidget {
  final Occurrence occurrence;
  final bool isSelected;

  const _MapPin({
    required this.occurrence,
    required this.isSelected,
  });

  @override
  Widget build(BuildContext context) {
    Color pinColor = AppColors.secondary;
    IconData pinIcon = Icons.warning_rounded;

    if (occurrence.category.contains('Iluminação')) {
      pinColor = AppColors.warning;
      pinIcon = Icons.lightbulb_outline;
    } else if (occurrence.category.contains('Limpeza') ||
        occurrence.category.contains('Entulho')) {
      pinColor = AppColors.primary;
      pinIcon = Icons.delete_sweep;
    } else if (occurrence.category.contains('Água')) {
      pinColor = const Color(0xFF0284C7);
      pinIcon = Icons.water_drop;
    } else if (occurrence.status == 'Resolvido') {
      pinColor = AppColors.success;
      pinIcon = Icons.check_circle_outline;
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Label pill
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: isSelected ? AppColors.secondary : AppColors.outline,
              width: isSelected ? 1.5 : 1,
            ),
            boxShadow: const [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 4,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Text(
            occurrence.category,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: isSelected ? AppColors.secondary : AppColors.textPrimary,
            ),
          ),
        ),
        const SizedBox(height: 2),
        // Pin icon circle with pointer
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: isSelected ? 42 : 36,
          height: isSelected ? 42 : 36,
          decoration: BoxDecoration(
            color: pinColor,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2.5),
            boxShadow: [
              BoxShadow(
                color: pinColor.withValues(alpha: 0.4),
                blurRadius: isSelected ? 10 : 6,
                spreadRadius: isSelected ? 2 : 0,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Icon(pinIcon, color: Colors.white, size: isSelected ? 22 : 18),
        ),
      ],
    );
  }
}

class _MapCanvasPainter extends CustomPainter {
  final bool showRoute;
  final bool isDrivingMode;
  final double radiusKm;

  _MapCanvasPainter({
    required this.showRoute,
    required this.isDrivingMode,
    required this.radiusKm,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Background map terrain
    final bgPaint = Paint()..color = const Color(0xFFE9ECEF);
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), bgPaint);

    // 2. Parks / Green zones
    final parkPaint = Paint()..color = const Color(0xFFD8F3DC);
    final parkBorder = Paint()
      ..color = const Color(0xFFB7E4C7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    final parkPath = Path()
      ..moveTo(size.width * 0.1, size.height * 0.3)
      ..cubicTo(
        size.width * 0.15,
        size.height * 0.22,
        size.width * 0.45,
        size.height * 0.24,
        size.width * 0.45,
        size.height * 0.36,
      )
      ..cubicTo(
        size.width * 0.45,
        size.height * 0.45,
        size.width * 0.2,
        size.height * 0.46,
        size.width * 0.1,
        size.height * 0.38,
      )
      ..close();

    canvas.drawPath(parkPath, parkPaint);
    canvas.drawPath(parkPath, parkBorder);

    // Park label
    final textPainter = TextPainter(
      text: const TextSpan(
        text: 'Praça das Árvores',
        style: TextStyle(
          color: Color(0xFF2D6A4F),
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    textPainter.paint(canvas, Offset(size.width * 0.18, size.height * 0.33));

    // Secondary park
    final park2Path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(size.width * 0.65, size.height * 0.65, size.width * 0.3, size.height * 0.15),
          const Radius.circular(16),
        ),
      );
    canvas.drawPath(park2Path, parkPaint);

    // 3. Radius indicator (if filter applied)
    if (radiusKm < 9.0) {
      final radiusPaint = Paint()
        ..color = AppColors.primary.withValues(alpha: 0.05)
        ..style = PaintingStyle.fill;
      final radiusBorder = Paint()
        ..color = AppColors.primary.withValues(alpha: 0.2)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5;

      final center = Offset(size.width * 0.45, size.height * 0.58);
      final r = (radiusKm / 3.0) * (size.width * 0.45);
      canvas.drawCircle(center, r, radiusPaint);
      canvas.drawCircle(center, r, radiusBorder);
    }

    // 4. City Streets & Avenues
    final streetPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final streetBorder = Paint()
      ..color = const Color(0xFFCED4DA)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    void drawRoad(Path path, double width) {
      streetBorder.strokeWidth = width + 2;
      canvas.drawPath(path, streetBorder);
      streetPaint.strokeWidth = width;
      canvas.drawPath(path, streetPaint);
    }

    // Main Avenue 1 (Diagonal top to bottom right)
    final av1 = Path()
      ..moveTo(0, size.height * 0.25)
      ..lineTo(size.width, size.height * 0.35);
    drawRoad(av1, 22);

    // Main Avenue 2 (Vertical central)
    final av2 = Path()
      ..moveTo(size.width * 0.45, 0)
      ..lineTo(size.width * 0.42, size.height);
    drawRoad(av2, 20);

    // Street 3 (Horizontal middle)
    final st3 = Path()
      ..moveTo(0, size.height * 0.58)
      ..lineTo(size.width, size.height * 0.54);
    drawRoad(st3, 18);

    // Street 4 (Vertical right)
    final st4 = Path()
      ..moveTo(size.width * 0.8, 0)
      ..lineTo(size.width * 0.75, size.height);
    drawRoad(st4, 16);

    // Street 5 (Cross street)
    final st5 = Path()
      ..moveTo(size.width * 0.15, size.height * 0.1)
      ..lineTo(size.width * 0.45, size.height * 0.75);
    drawRoad(st5, 14);

    // Street labels
    void drawStreetName(String name, Offset offset, [double angle = 0]) {
      canvas.save();
      canvas.translate(offset.dx, offset.dy);
      canvas.rotate(angle);
      final sp = TextPainter(
        text: TextSpan(
          text: name,
          style: const TextStyle(
            color: Color(0xFF6C757D),
            fontSize: 9.5,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.2,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      sp.paint(canvas, Offset.zero);
      canvas.restore();
    }

    drawStreetName('Av. Central do Bairro', Offset(size.width * 0.48, size.height * 0.30), 0.1);
    drawStreetName('Rua das Acácias', Offset(size.width * 0.08, size.height * 0.55), -0.05);
    drawStreetName('Rua Ipê Amarelo', Offset(size.width * 0.46, size.height * 0.70));

    // 5. Draw Navigation Route if enabled
    if (showRoute) {
      final routePath = Path()
        ..moveTo(size.width * 0.45, size.height * 0.58) // User GPS
        ..lineTo(size.width * 0.45, size.height * 0.54)
        ..lineTo(size.width * 0.38, size.height * 0.54)
        ..lineTo(size.width * 0.38, size.height * 0.42); // Target Occurrence

      // Route shadow / outer glow
      final routeGlow = Paint()
        ..color = (isDrivingMode ? AppColors.primary : AppColors.secondary).withValues(alpha: 0.3)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 10
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      canvas.drawPath(routePath, routeGlow);

      // Route main line
      final routeLine = Paint()
        ..color = isDrivingMode ? AppColors.primary : AppColors.secondary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      canvas.drawPath(routePath, routeLine);

      // Route dashed center line
      final dashPaint = Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round;

      // Draw dashed pattern
      final pathMetrics = routePath.computeMetrics();
      for (final metric in pathMetrics) {
        double distance = 0;
        while (distance < metric.length) {
          final extractPath = metric.extractPath(distance, distance + 8);
          canvas.drawPath(extractPath, dashPaint);
          distance += 16;
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _MapCanvasPainter oldDelegate) {
    return oldDelegate.showRoute != showRoute ||
        oldDelegate.isDrivingMode != isDrivingMode ||
        oldDelegate.radiusKm != radiusKm;
  }
}
