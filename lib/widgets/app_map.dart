import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../core/app_colors.dart';

/// One pin on the map.
class MapPin {
  final LatLng point;
  final String label; // "1", "2"... or "" for a pin without a number
  final VoidCallback? onTap;

  const MapPin({required this.point, this.label = '', this.onTap});
}

/// A real OpenStreetMap map in the app's style:
/// warm (beige) tiles, navy numbered pins and an optional gold dashed route.
class AppMap extends StatelessWidget {
  final MapController controller;
  final List<MapPin> pins;
  final bool showRoute; // connect the pins with a dashed gold line
  final EdgeInsets
      fitPadding; // free space around the pins (e.g. above the bottom sheet)

  const AppMap({
    super.key,
    required this.controller,
    required this.pins,
    this.showRoute = false,
    this.fitPadding = const EdgeInsets.all(60),
  });

  /// Moves the camera so every pin is visible.
  static void fitPins(
      MapController controller, List<MapPin> pins, EdgeInsets padding) {
    if (pins.isEmpty) return;
    controller.fitCamera(CameraFit.bounds(
      bounds: LatLngBounds.fromPoints(pins.map((p) => p.point).toList()),
      padding: padding,
      maxZoom: 15,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final List<LatLng> points = pins.map((p) => p.point).toList();

    return FlutterMap(
      mapController: controller,
      options: MapOptions(
        // Start with all pins visible
        initialCameraFit: points.isEmpty
            ? null
            : CameraFit.bounds(
                bounds: LatLngBounds.fromPoints(points),
                padding: fitPadding,
                maxZoom: 15),
        initialCenter: const LatLng(
            26.8, 30.8), // center of Egypt (used when there are no pins)
        initialZoom: 5.5,
        backgroundColor: const Color(0xFFEFE9DE),
        interactionOptions: const InteractionOptions(
            flags: InteractiveFlag.all & ~InteractiveFlag.rotate),
      ),
      children: [
        // 1. Map tiles from OpenStreetMap, tinted to match the beige design
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.egyptexplorer.egypt_explorer',
          tileBuilder: (context, tileWidget, tile) => ColorFiltered(
            colorFilter: const ColorFilter.matrix(_warmFilter),
            child: tileWidget,
          ),
        ),

        // 2. Gold dashed route between the stops
        if (showRoute && points.length > 1)
          PolylineLayer(
            polylines: [
              Polyline(
                points: points,
                color: AppColors.gold,
                strokeWidth: 4,
                pattern: StrokePattern.dashed(segments: const [12, 8]),
              ),
            ],
          ),

        // 3. Navy pins
        MarkerLayer(
          markers: [
            for (final pin in pins)
              Marker(
                point: pin.point,
                width: 36,
                height: 44,
                alignment:
                    Alignment.topCenter, // the tip of the pin is on the point
                child: GestureDetector(
                    onTap: pin.onTap, child: _PinWidget(label: pin.label)),
              ),
          ],
        ),

        // 4. Attribution required by OpenStreetMap
        const SimpleAttributionWidget(
            source: Text('OpenStreetMap contributors')),
      ],
    );
  }

  /// Color matrix: less saturation + a warm beige tone.
  static const List<double> _warmFilter = [
    0.75, 0.20, 0.05, 0, 12, //
    0.15, 0.75, 0.05, 0, 8, //
    0.10, 0.15, 0.60, 0, 0, //
    0, 0, 0, 1, 0,
  ];
}

/// Navy map pin with a white number inside.
class _PinWidget extends StatelessWidget {
  final String label;

  const _PinWidget({required this.label});

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.topCenter,
      children: [
        const Icon(Icons.location_on,
            size: 44,
            color: AppColors.navy,
            shadows: [
              Shadow(
                  color: Color(0x55000000), blurRadius: 6, offset: Offset(0, 2))
            ]),
        Positioned(
          top: 9,
          child: Container(
            width: 18,
            height: 18,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.navy,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.white, width: 1.5),
            ),
            child: label.isEmpty
                ? const Icon(Icons.circle, size: 6, color: AppColors.gold)
                : Text(label,
                    style: const TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        color: AppColors.white)),
          ),
        ),
      ],
    );
  }
}
