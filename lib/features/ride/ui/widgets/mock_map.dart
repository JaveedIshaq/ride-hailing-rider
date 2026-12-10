import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:rider_app/core/design_system/tokens.dart';
import 'package:rider_app/features/ride/data/model/lat_lng.dart';

/// A map placeholder drawn with CustomPaint (no API keys, allowed by the
/// brief). Pickup = white dot with an ink ring, destination = ink square,
/// route = 4 px ink line, driver = ink rounded square with a car, animated
/// between location updates.
///
/// Performance on low-end phones: the static layer (blocks, roads, route,
/// pins) and the moving driver are separate painters inside a
/// RepaintBoundary, so a location tick only repaints the driver.
class MockMap extends StatelessWidget {
  const MockMap({
    super.key,
    this.pickup,
    this.destination,
    this.driver,
    this.nearby = const [],
    this.showRoute = true,
    this.dimDriver = false,
    this.bottomInset = 0,
  });

  final LatLng? pickup;
  final LatLng? destination;
  final LatLng? driver;
  final List<LatLng> nearby;
  final bool showRoute;

  /// Location is stale: draw the driver faded at its last known position.
  final bool dimDriver;

  /// Space covered by a bottom sheet, so pins stay visible above it.
  final double bottomInset;

  @override
  Widget build(BuildContext context) {
    final points = [?pickup, ?destination, ?driver, ...nearby];
    final bounds = _Bounds.around(points);
    return Semantics(
      label: 'Map',
      child: RepaintBoundary(
        child: LayoutBuilder(
          builder: (context, c) {
            final size = Size(c.maxWidth, c.maxHeight);
            final project = _Projection(bounds, size, bottomInset);
            return Stack(
              fit: StackFit.expand,
              children: [
                CustomPaint(
                  painter: _StaticMapPainter(
                    project: project,
                    pickup: pickup,
                    destination: destination,
                    nearby: nearby,
                    showRoute: showRoute,
                  ),
                ),
                if (driver != null)
                  TweenAnimationBuilder<LatLng>(
                    tween: _LatLngTween(end: driver!),
                    duration: const Duration(milliseconds: 900),
                    curve: Curves.linear,
                    builder: (context, pos, _) => CustomPaint(
                      painter: _DriverPainter(project.toOffset(pos), dimmed: dimDriver),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Bounds {
  const _Bounds(this.minLat, this.maxLat, this.minLng, this.maxLng);

  factory _Bounds.around(List<LatLng> points) {
    if (points.isEmpty) return const _Bounds(33.51, 33.54, 73.09, 73.12);
    var minLat = points.map((p) => p.lat).reduce(math.min);
    var maxLat = points.map((p) => p.lat).reduce(math.max);
    var minLng = points.map((p) => p.lng).reduce(math.min);
    var maxLng = points.map((p) => p.lng).reduce(math.max);
    // At least ~2 km across, so one point doesn't fill the screen.
    const minSpan = 0.02;
    if (maxLat - minLat < minSpan) {
      final c = (maxLat + minLat) / 2;
      minLat = c - minSpan / 2;
      maxLat = c + minSpan / 2;
    }
    if (maxLng - minLng < minSpan) {
      final c = (maxLng + minLng) / 2;
      minLng = c - minSpan / 2;
      maxLng = c + minSpan / 2;
    }
    return _Bounds(minLat, maxLat, minLng, maxLng);
  }

  final double minLat, maxLat, minLng, maxLng;
}

/// Lat/lng -> pixels: a linear map of the bounding box into the view,
/// with padding. y grows downward, latitude grows upward.
class _Projection {
  _Projection(this.b, this.size, this.bottomInset);

  final _Bounds b;
  final Size size;
  final double bottomInset;

  Offset toOffset(LatLng p) {
    const pad = 48.0;
    final w = size.width - pad * 2;
    final h = math.max(80.0, size.height - bottomInset - pad * 2 - 40);
    final x = pad + (p.lng - b.minLng) / (b.maxLng - b.minLng) * w;
    final y = pad + 40 + (b.maxLat - p.lat) / (b.maxLat - b.minLat) * h;
    return Offset(x, y);
  }

  @override
  bool operator ==(Object other) =>
      other is _Projection && other.size == size && other.bottomInset == bottomInset &&
      other.b.minLat == b.minLat && other.b.maxLat == b.maxLat &&
      other.b.minLng == b.minLng && other.b.maxLng == b.maxLng;

  @override
  int get hashCode => Object.hash(size, bottomInset, b.minLat, b.maxLat, b.minLng, b.maxLng);
}

class _StaticMapPainter extends CustomPainter {
  _StaticMapPainter({
    required this.project,
    required this.pickup,
    required this.destination,
    required this.nearby,
    required this.showRoute,
  });

  final _Projection project;
  final LatLng? pickup;
  final LatLng? destination;
  final List<LatLng> nearby;
  final bool showRoute;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = AkPalette.muted);

    // City blocks between white roads.
    const block = 72.0;
    const road = 10.0;
    final blockPaint = Paint()..color = AkPalette.border;
    for (var x = -20.0; x < size.width; x += block + road) {
      for (var y = -30.0; y < size.height; y += block + road) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH(x, y, block, block), const Radius.circular(6)),
          blockPaint,
        );
      }
    }

    final a = pickup == null ? null : project.toOffset(pickup!);
    final b = destination == null ? null : project.toOffset(destination!);

    if (showRoute && a != null && b != null) {
      // An L-shaped route along the "roads" looks more like a street route.
      final corner = Offset(b.dx, a.dy);
      final route = Path()
        ..moveTo(a.dx, a.dy)
        ..lineTo(corner.dx, corner.dy)
        ..lineTo(b.dx, b.dy);
      canvas.drawPath(
        route,
        Paint()
          ..color = AkPalette.ink
          ..strokeWidth = 4
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round,
      );
    }

    for (final n in nearby) {
      final o = project.toOffset(n);
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromCenter(center: o, width: 18, height: 18), const Radius.circular(5)),
        Paint()..color = AkPalette.ink.withValues(alpha: 0.85),
      );
    }

    if (b != null) {
      canvas.drawRect(Rect.fromCenter(center: b, width: 18, height: 18), Paint()..color = AkPalette.ink);
      canvas.drawRect(Rect.fromCenter(center: b, width: 6, height: 6), Paint()..color = Colors.white);
    }
    if (a != null) {
      canvas.drawCircle(a, 11, Paint()..color = AkPalette.ink);
      canvas.drawCircle(a, 6.5, Paint()..color = Colors.white);
    }
  }

  @override
  bool shouldRepaint(_StaticMapPainter old) =>
      old.project != project || old.pickup != pickup || old.destination != destination ||
      old.showRoute != showRoute || !_sameList(old.nearby, nearby);

  static bool _sameList(List<LatLng> a, List<LatLng> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}

class _DriverPainter extends CustomPainter {
  _DriverPainter(this.at, {required this.dimmed});

  final Offset at;
  final bool dimmed;

  @override
  void paint(Canvas canvas, Size size) {
    final color = dimmed ? AkPalette.decorative : AkPalette.ink;
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromCenter(center: at, width: 30, height: 30), const Radius.circular(9)),
      Paint()..color = color,
    );
    final icon = Icons.directions_car_rounded;
    final tp = TextPainter(
      text: TextSpan(
        text: String.fromCharCode(icon.codePoint),
        style: TextStyle(fontSize: 18, fontFamily: icon.fontFamily, package: icon.fontPackage, color: Colors.white),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, at - Offset(tp.width / 2, tp.height / 2));
  }

  @override
  bool shouldRepaint(_DriverPainter old) => old.at != at || old.dimmed != dimmed;
}

class _LatLngTween extends Tween<LatLng> {
  _LatLngTween({required LatLng end}) : super(begin: end, end: end);

  @override
  LatLng lerp(double t) => LatLng(
    lat: begin!.lat + (end!.lat - begin!.lat) * t,
    lng: begin!.lng + (end!.lng - begin!.lng) * t,
  );
}
