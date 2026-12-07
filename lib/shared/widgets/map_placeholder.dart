import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text.dart';

class MapMarker {
  final String id;
  final double latitude;
  final double longitude;
  final String label;
  const MapMarker(this.id, this.latitude, this.longitude, this.label);
}

/// Stylised map used in Phase 1.
///
/// Phase 2 swaps this widget for `GoogleMap` with the same inputs:
/// a list of [markers], the [selectedId] and an [onMarkerTap] callback,
/// so the screens using it do not change.
class MapPlaceholder extends StatelessWidget {
  final List<MapMarker> markers;
  final String? selectedId;
  final ValueChanged<String>? onMarkerTap;
  final double? userLat;
  final double? userLng;
  final double height;

  /// Single draggable-pin mode for picking an address.
  final bool pinMode;

  const MapPlaceholder({
    super.key,
    this.markers = const [],
    this.selectedId,
    this.onMarkerTap,
    this.userLat,
    this.userLng,
    this.height = 260,
    this.pinMode = false,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: SizedBox(
        height: height,
        child: LayoutBuilder(builder: (context, box) {
          final pts = [
            ...markers.map((m) => (m.latitude, m.longitude)),
            if (userLat != null) (userLat!, userLng!),
          ];
          Offset project(double lat, double lng) {
            if (pts.isEmpty) return box.biggest.center(Offset.zero);
            final lats = pts.map((p) => p.$1);
            final lngs = pts.map((p) => p.$2);
            final minLat = lats.reduce((a, b) => a < b ? a : b) - 0.008;
            final maxLat = lats.reduce((a, b) => a > b ? a : b) + 0.008;
            final minLng = lngs.reduce((a, b) => a < b ? a : b) - 0.008;
            final maxLng = lngs.reduce((a, b) => a > b ? a : b) + 0.008;
            final x = (lng - minLng) / (maxLng - minLng);
            final y = 1 - (lat - minLat) / (maxLat - minLat);
            return Offset(
              24 + x * (box.maxWidth - 48),
              30 + y * (box.maxHeight - 60),
            );
          }

          return Stack(
            children: [
              Positioned.fill(child: CustomPaint(painter: _MapPainter())),
              if (userLat != null && !pinMode)
                _positioned(project(userLat!, userLng!), const _UserDot()),
              for (final m in markers)
                _positioned(
                  project(m.latitude, m.longitude),
                  _Pin(
                    selected: m.id == selectedId,
                    onTap: () => onMarkerTap?.call(m.id),
                    label: m.label,
                  ),
                  anchorBottom: true,
                ),
              if (pinMode)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.only(bottom: 36),
                    child: _Pin(selected: true, label: 'Pickup location'),
                  ),
                ),
              Positioned(
                left: 12,
                bottom: 12,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppColors.white.withValues(alpha: .92),
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                  child: Text('Map preview · Google Maps in Phase 2',
                      style: AppText.caption.copyWith(fontSize: 10.5)),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  Widget _positioned(Offset p, Widget child, {bool anchorBottom = false}) =>
      Positioned(
        left: p.dx - 22,
        top: anchorBottom ? p.dy - 44 : p.dy - 22,
        child: SizedBox(width: 44, height: 44, child: Center(child: child)),
      );
}

class _Pin extends StatelessWidget {
  final bool selected;
  final VoidCallback? onTap;
  final String label;
  const _Pin({required this.selected, this.onTap, required this.label});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: onTap != null,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedScale(
          scale: selected ? 1.2 : 1,
          duration: const Duration(milliseconds: 180),
          child: Icon(
            Icons.location_on_rounded,
            size: 40,
            color: selected ? AppColors.forestBlack : AppColors.darkGreen,
            shadows: const [Shadow(color: Color(0x33000000), blurRadius: 6)],
          ),
        ),
      ),
    );
  }
}

class _UserDot extends StatelessWidget {
  const _UserDot();
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        color: AppColors.info.withValues(alpha: .18),
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: AppColors.info,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.white, width: 2.5),
          ),
        ),
      ),
    );
  }
}

class _MapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    canvas.drawRect(Offset.zero & s, Paint()..color = const Color(0xFFEFF2EA));

    final park = Paint()..color = AppColors.softGreen;
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(s.width * .05, s.height * .08, s.width * .28,
                s.height * .26),
            const Radius.circular(18)),
        park);
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(s.width * .62, s.height * .6, s.width * .32,
                s.height * .3),
            const Radius.circular(18)),
        park);

    final water = Paint()
      ..color = const Color(0xFFD5E8EE)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 18
      ..strokeCap = StrokeCap.round;
    final river = Path()
      ..moveTo(-10, s.height * .78)
      ..cubicTo(s.width * .3, s.height * .62, s.width * .45, s.height * .98,
          s.width + 10, s.height * .82);
    canvas.drawPath(river, water);

    final road = Paint()
      ..color = AppColors.white
      ..strokeWidth = 9
      ..strokeCap = StrokeCap.round;
    final minor = Paint()
      ..color = AppColors.white
      ..strokeWidth = 4;
    for (var i = 1; i < 6; i++) {
      final y = s.height * i / 6;
      canvas.drawLine(Offset(0, y), Offset(s.width, y), minor);
    }
    for (var i = 1; i < 5; i++) {
      final x = s.width * i / 5;
      canvas.drawLine(Offset(x, 0), Offset(x, s.height), minor);
    }
    canvas.drawLine(Offset(0, s.height * .45),
        Offset(s.width, s.height * .38), road);
    canvas.drawLine(Offset(s.width * .42, 0),
        Offset(s.width * .5, s.height), road);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
