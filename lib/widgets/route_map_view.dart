import 'dart:math';

import 'package:flutter/material.dart';

import '../models/trip_models.dart';
import '../services/trip_simulation_service.dart';

/// A convincing, fully local map-like visualization of the trip route.
///
/// This intentionally avoids any real map SDK / API key so the prototype
/// runs anywhere with zero setup. It draws a stylized street grid, the
/// route as a road, start/end pins, and an animated driver marker that
/// glides along the route as [TripSimulationService.progress] advances.
class RouteMapView extends StatelessWidget {
  const RouteMapView({super.key, required this.service});

  final TripSimulationService service;

  @override
  Widget build(BuildContext context) {
    final alertColor = service.activeAlert?.color;

    return AspectRatio(
      aspectRatio: 4 / 3.1,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 400),
          decoration: BoxDecoration(
            border: Border.all(
              color: alertColor?.withValues(alpha: 0.6) ?? Colors.transparent,
              width: 3,
            ),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              CustomPaint(painter: _MapPainter()),
              LayoutBuilder(
                builder: (context, constraints) {
                  final size = Size(constraints.maxWidth, constraints.maxHeight);
                  return Stack(
                    children: [
                      _pin(
                        size,
                        TripSimulationService.route.first,
                        icon: Icons.school_rounded,
                        color: const Color(0xFF2455C9),
                      ),
                      _pin(
                        size,
                        TripSimulationService.route.last,
                        icon: Icons.home_rounded,
                        color: const Color(0xFF16A34A),
                      ),
                      AnimatedPositioned(
                        duration: const Duration(milliseconds: 1850),
                        curve: Curves.linear,
                        left: service.driverPosition.dx * size.width - 22,
                        top: service.driverPosition.dy * size.height - 22,
                        child: _DriverMarker(alert: service.activeAlert != null),
                      ),
                    ],
                  );
                },
              ),
              Positioned(
                left: 12,
                top: 12,
                child: _MapChip(status: service.status),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _pin(Size size, Offset norm, {required IconData icon, required Color color}) {
    return Positioned(
      left: norm.dx * size.width - 14,
      top: norm.dy * size.height - 14,
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: color, width: 2),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.15), blurRadius: 4),
          ],
        ),
        child: Icon(icon, size: 15, color: color),
      ),
    );
  }
}

class _MapChip extends StatelessWidget {
  const _MapChip({required this.status});
  final TripStatus status;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 4),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.map_rounded, size: 14, color: Color(0xFF64748B)),
          const SizedBox(width: 4),
          Text(
            status == TripStatus.arrived ? 'Trip complete' : 'Live route',
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF475569)),
          ),
        ],
      ),
    );
  }
}

class _DriverMarker extends StatefulWidget {
  const _DriverMarker({required this.alert});
  final bool alert;

  @override
  State<_DriverMarker> createState() => _DriverMarkerState();
}

class _DriverMarkerState extends State<_DriverMarker> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.alert ? const Color(0xFFDC2626) : const Color(0xFF2455C9);
    return SizedBox(
      width: 44,
      height: 44,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final scale = 1 + (_controller.value * 0.35);
          return Stack(
            alignment: Alignment.center,
            children: [
              Transform.scale(
                scale: scale,
                child: Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: color.withValues(alpha: 0.18 * (1 - _controller.value * 0.6)),
                  ),
                ),
              ),
              child!,
            ],
          );
        },
        child: Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2.5),
            boxShadow: [
              BoxShadow(color: color.withValues(alpha: 0.5), blurRadius: 6, spreadRadius: 1),
            ],
          ),
          child: const Icon(Icons.directions_car_rounded, size: 15, color: Colors.white),
        ),
      ),
    );
  }
}

class _MapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Base "terrain".
    final bg = Paint()..color = const Color(0xFFEAF1FB);
    canvas.drawRect(Offset.zero & size, bg);

    // Faint street grid to sell the map feel.
    final gridPaint = Paint()
      ..color = const Color(0xFFD3E0F4)
      ..strokeWidth = 1;
    const gridCount = 7;
    for (var i = 1; i < gridCount; i++) {
      final dx = size.width * i / gridCount;
      canvas.drawLine(Offset(dx, 0), Offset(dx, size.height), gridPaint);
      final dy = size.height * i / gridCount;
      canvas.drawLine(Offset(0, dy), Offset(size.width, dy), gridPaint);
    }

    // A couple of soft "blocks" for depth.
    final blockPaint = Paint()..color = const Color(0xFFDDE8FA);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.62, size.height * 0.08, size.width * 0.28, size.height * 0.22),
        const Radius.circular(10),
      ),
      blockPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.08, size.height * 0.62, size.width * 0.22, size.height * 0.28),
        const Radius.circular(10),
      ),
      blockPaint,
    );

    // Route path.
    final points = TripSimulationService.route.map((p) => Offset(p.dx * size.width, p.dy * size.height)).toList();
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (final p in points.skip(1)) {
      path.lineTo(p.dx, p.dy);
    }

    final roadOutline = Paint()
      ..color = const Color(0xFFB8CBEA)
      ..strokeWidth = 12
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(path, roadOutline);

    final road = Paint()
      ..color = Colors.white
      ..strokeWidth = 8
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(path, road);

    // Dashed centerline.
    final dashPaint = Paint()
      ..color = const Color(0xFFB8CBEA)
      ..strokeWidth = 2;
    for (var i = 0; i < points.length - 1; i++) {
      _drawDashedSegment(canvas, points[i], points[i + 1], dashPaint);
    }
  }

  void _drawDashedSegment(Canvas canvas, Offset a, Offset b, Paint paint) {
    const dashLen = 6.0, gapLen = 5.0;
    final total = (b - a).distance;
    final dir = (b - a) / max(total, 0.0001);
    var travelled = 0.0;
    while (travelled < total) {
      final start = a + dir * travelled;
      final end = a + dir * min(travelled + dashLen, total);
      canvas.drawLine(start, end, paint);
      travelled += dashLen + gapLen;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
