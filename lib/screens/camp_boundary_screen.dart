import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../constants/app_theme.dart';
import '../models/camp_boundary.dart';
import '../providers/location_provider.dart';
import '../services/location_service.dart';
import '../utils/formatters.dart';
import '../utils/geo_utils.dart';
import 'location_events_screen.dart';

class CampBoundaryScreen extends StatelessWidget {
  const CampBoundaryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final loc = context.watch<LocationProvider>();
    final inside = loc.isInside;
    final outside = loc.isOutside;
    final color = outside
        ? AppTheme.errorColor
        : inside
            ? AppTheme.successColor
            : AppTheme.textSecondary;
    final title = outside
        ? 'You are Outside Camp'
        : inside
            ? 'You are Inside Camp'
            : 'Checking your location...';
    final distance = loc.distanceFromCenter;

    return Scaffold(
      backgroundColor: AppTheme.lightBackground,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppTheme.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Camp Status',
          style: TextStyle(color: AppTheme.textPrimary, fontSize: 18, fontWeight: FontWeight.w600),
        ),
        centerTitle: false,
      ),
      body: Column(
        children: [
          // Status card
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [color, color.withValues(alpha: 0.8)],
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(color: color.withValues(alpha: 0.3), blurRadius: 12, offset: const Offset(0, 4)),
              ],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    outside ? Icons.warning_amber_rounded : inside ? Icons.check_circle : Icons.gps_not_fixed,
                    color: Colors.white,
                    size: 32,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                      const SizedBox(height: 4),
                      Text(
                        loc.error ??
                            (loc.updatedAt != null
                                ? 'Last updated: ${Formatters.timeAgo(loc.updatedAt!).toLowerCase()}'
                                : 'Waiting for location...'),
                        style: const TextStyle(fontSize: 13, color: Colors.white),
                      ),
                      if (distance != null && loc.boundary != null)
                        Text(
                          '${distance.round()} m from camp center (boundary ${loc.boundary!.radiusMeters.round()} m)',
                          style: const TextStyle(fontSize: 12, color: Colors.white70),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Actions
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: loc.loading ? null : loc.refresh,
                    icon: loc.loading
                        ? const SizedBox(
                            width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                        : const Icon(Icons.my_location, size: 20),
                    label: const Text('Refresh Location',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 0,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                _OutsideTodayChip(duration: loc.outsideToday),
              ],
            ),
          ),
          if (loc.canSimulate)
            TextButton.icon(
              onPressed: loc.loading ? null : loc.toggleSimulatedOutside,
              icon: const Icon(Icons.science_outlined, size: 18),
              label: Text(loc.simulatingOutside
                  ? 'Demo: walk back into camp'
                  : 'Demo: simulate leaving camp'),
            ),

          // Map
          Expanded(
            child: Container(
              margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 2)),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: loc.boundary == null
                    ? const Center(child: CircularProgressIndicator(color: AppTheme.primaryColor))
                    : CustomPaint(
                        size: Size.infinite,
                        painter: CampMapPainter(
                          boundary: loc.boundary!,
                          position: loc.position,
                          inside: !outside,
                        ),
                        child: Align(
                          alignment: Alignment.topLeft,
                          child: Container(
                            margin: const EdgeInsets.all(12),
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                              boxShadow: [
                                BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 8),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.location_city, size: 16, color: AppTheme.primaryColor),
                                const SizedBox(width: 6),
                                Text(
                                  loc.boundary!.name,
                                  style: const TextStyle(
                                      fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.textPrimary),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
              ),
            ),
          ),

          // History button
          Container(
            margin: const EdgeInsets.all(16),
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const LocationEventsScreen()),
              ),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                side: const BorderSide(color: AppTheme.primaryColor),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.history, size: 20, color: AppTheme.primaryColor),
                  SizedBox(width: 8),
                  Text('View My Location Details',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppTheme.primaryColor)),
                  SizedBox(width: 4),
                  Icon(Icons.arrow_forward, size: 18, color: AppTheme.primaryColor),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OutsideTodayChip extends StatelessWidget {
  final Duration duration;
  const _OutsideTodayChip({required this.duration});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.borderColor),
      ),
      child: Column(
        children: [
          const Text('Outside today', style: TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
          Text(Formatters.duration(duration),
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
        ],
      ),
    );
  }
}

/// Draws the camp circle and the student's position at true scale.
class CampMapPainter extends CustomPainter {
  final CampBoundary boundary;
  final GeoPoint? position;
  final bool inside;

  CampMapPainter({required this.boundary, required this.position, required this.inside});

  @override
  void paint(Canvas canvas, Size size) {
    // Background
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.green.shade100, Colors.green.shade200],
        ).createShader(Offset.zero & size),
    );
    final grid = Paint()
      ..color = Colors.grey.withValues(alpha: 0.2)
      ..strokeWidth = 1;
    for (double x = 0; x < size.width; x += 40) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), grid);
    }
    for (double y = 0; y < size.height; y += 40) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }

    // Scale so the boundary plus the student's position both fit.
    final center = size.center(Offset.zero);
    var offset = (east: 0.0, north: 0.0);
    if (position != null) {
      offset = GeoUtils.offsetMeters(
          boundary.centerLatitude, boundary.centerLongitude, position!.latitude, position!.longitude);
    }
    final farthest = math.max(
        boundary.radiusMeters, math.sqrt(offset.east * offset.east + offset.north * offset.north));
    final scale = (math.min(size.width, size.height) / 2 - 30) / (farthest * 1.1);

    final r = boundary.radiusMeters * scale;
    canvas.drawCircle(center, r, Paint()..color = AppTheme.primaryColor.withValues(alpha: 0.12));
    canvas.drawCircle(
      center,
      r,
      Paint()
        ..color = AppTheme.primaryColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
    canvas.drawCircle(center, 4, Paint()..color = AppTheme.primaryColor);

    if (position != null) {
      final p = center + Offset(offset.east * scale, -offset.north * scale);
      final color = inside ? AppTheme.successColor : AppTheme.errorColor;
      canvas.drawCircle(p, 18, Paint()..color = color.withValues(alpha: 0.25));
      canvas.drawCircle(p, 10, Paint()..color = color);
      canvas.drawCircle(
        p,
        10,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
      final tp = TextPainter(
        text: const TextSpan(
          text: 'You',
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.textPrimary),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, p + Offset(-tp.width / 2, 16));
    }
  }

  @override
  bool shouldRepaint(covariant CampMapPainter old) =>
      old.position != position || old.inside != inside || old.boundary != boundary;
}
