import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/app_colors.dart';
import '../../core/app_strings.dart';
import '../../core/app_text_styles.dart';
import '../../core/formatters.dart';
import '../../core/place_localizations.dart';
import '../../models/trip.dart';
import '../../services/trip_service.dart';
import '../../widgets/app_map.dart';
import '../../widgets/common.dart';

/// Route of one day on a real map.
///
///   (←)   [ Day 1 · Ancient Wonders | 4 stops · 18.4 km ]   (◎)
///   MAP with numbered pins and a dashed gold line
///   Bottom sheet: VISITING ORDER / Cairo highlights / [Start]
///                 list of stops (drag ☰ to change the order)
class RouteMapScreen extends StatefulWidget {
  final TripDay day;

  const RouteMapScreen({super.key, required this.day});

  @override
  State<RouteMapScreen> createState() => _RouteMapScreenState();
}

class _RouteMapScreenState extends State<RouteMapScreen> {
  final MapController _mapController = MapController();
  bool _savingOrder = false;

  static const double _roadFactor =
      1.3; // roads are ~30% longer than a straight line
  static const double _citySpeedKmh = 25; // average speed in the city

  List<TripStop> get _stops => widget.day.stops;

  // ---------------------------------------------------------------------------
  // Calculations
  // ---------------------------------------------------------------------------

  /// Road distance (km) between stop [i] and stop [i + 1].
  double _legKm(int i) {
    final a = _stops[i].place;
    final b = _stops[i + 1].place;
    return Formatters.distanceKm(a.lat, a.lng, b.lat, b.lng) * _roadFactor;
  }

  /// Total distance of the day.
  double get _totalKm {
    double total = 0;
    for (int i = 0; i < _stops.length - 1; i++) {
      total += _legKm(i);
    }
    return total;
  }

  /// Travel time (minutes) from stop [i] to the next one (at least 5 minutes).
  int _legMinutes(int i) {
    final int minutes = (_legKm(i) / _citySpeedKmh * 60).round();
    return minutes < 5 ? 5 : minutes;
  }

  List<MapPin> get _pins => [
        for (int i = 0; i < _stops.length; i++)
          MapPin(
              point: LatLng(_stops[i].place.lat, _stops[i].place.lng),
              label: '${i + 1}'),
      ];

  EdgeInsets _fitPadding(BuildContext context) {
    final double sheetHeight = MediaQuery.of(context).size.height * 0.46;
    return EdgeInsets.fromLTRB(50, 120, 50, sheetHeight + 30);
  }

  // ---------------------------------------------------------------------------
  // Actions
  // ---------------------------------------------------------------------------

  /// The user dragged a stop to a new place in the list.
  /// Persist the new order with its original time slots as one server operation.
  Future<void> _onReorder(int oldIndex, int newIndex) async {
    if (_savingOrder) {
      return;
    }
    if (oldIndex == newIndex) {
      return;
    }
    _savingOrder = true;
    final List<TripStop> previousStops = List<TripStop>.from(_stops);
    final Map<int, int> previousPositions = {
      for (final stop in previousStops) stop.id: stop.position,
    };
    final Map<int, String> previousTimes = {
      for (final stop in previousStops) stop.id: stop.startTime,
    };
    final List<String> times = _stops.map((s) => s.startTime).toList();

    setState(() {
      final TripStop moved = _stops.removeAt(oldIndex);
      _stops.insert(newIndex, moved);
      for (int i = 0; i < _stops.length; i++) {
        _stops[i].position = i + 1;
        _stops[i].startTime = times[i];
      }
    });

    try {
      await TripService.instance.saveStopOrder(widget.day);
    } catch (_) {
      for (final stop in previousStops) {
        stop.position = previousPositions[stop.id]!;
        stop.startTime = previousTimes[stop.id]!;
      }
      if (mounted) {
        setState(() {
          _stops
            ..clear()
            ..addAll(previousStops);
        });
        showMessage(context, 'Could not save the new order.'.tr(context));
      }
    } finally {
      _savingOrder = false;
    }
  }

  /// Opens Google Maps with turn-by-turn directions through all the stops.
  Future<void> _start() async {
    if (_stops.isEmpty) return;
    String point(TripStop s) => '${s.place.lat},${s.place.lng}';

    final Uri uri = Uri.https('www.google.com', '/maps/dir/', {
      'api': '1',
      'origin': point(_stops.first),
      'destination': point(_stops.last),
      if (_stops.length > 2)
        'waypoints': _stops.sublist(1, _stops.length - 1).map(point).join('|'),
    });
    final bool opened =
        await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && mounted) {
      showMessage(context, 'Could not open the maps app.'.tr(context));
    }
  }

  // ---------------------------------------------------------------------------
  // UI
  // ---------------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    final double sheetHeight = MediaQuery.of(context).size.height * 0.46;

    return Scaffold(
      body: Stack(
        children: [
          // Map (full screen, behind everything)
          Positioned.fill(
            child: AppMap(
              controller: _mapController,
              pins: _pins,
              showRoute: true,
              fitPadding: _fitPadding(context),
            ),
          ),

          // Bottom sheet
          Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: sheetHeight,
              child: _buildSheet()),

          // Top bar (last = drawn on top, pinned to the top edge)
          Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: SafeArea(child: _buildTopBar())),
        ],
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Row(
        children: [
          CircleIconButton(
              icon: Icons.arrow_back,
              background: AppColors.white,
              onTap: () => Navigator.pop(context)),
          const SizedBox(width: 10),
          Expanded(
            child: Container(
              height: 46,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: const [
                  BoxShadow(color: Color(0x14000000), blurRadius: 10)
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                      '${'Day ${widget.day.dayNumber}'.tr(context)} · ${widget.day.title}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.label),
                  const SizedBox(height: 2),
                  Text(
                      '${AppStrings.text(context, '${_stops.length} stops')} · ${_totalKm.toStringAsFixed(1)} كم',
                      style: AppTextStyles.tiny),
                ],
              ),
            ),
          ),
          const SizedBox(width: 10),
          CircleIconButton(
            icon: Icons.my_location,
            background: AppColors.white,
            onTap: () =>
                AppMap.fitPins(_mapController, _pins, _fitPadding(context)),
          ),
        ],
      ),
    );
  }

  Widget _buildSheet() {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
        boxShadow: [
          BoxShadow(
              color: Color(0x1A000000), blurRadius: 16, offset: Offset(0, -2))
        ],
      ),
      child: Column(
        children: [
          const SizedBox(height: 10),
          const SheetHandle(),
          const SizedBox(height: 14),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      RichText(
                        text: const TextSpan(
                          style: TextStyle(
                              fontFamily: 'Manrope',
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.8),
                          children: [
                            TextSpan(
                                text: 'VISITING ',
                                style: TextStyle(color: AppColors.gold)),
                            TextSpan(
                                text: 'ORDER',
                                style: TextStyle(color: AppColors.textGrey)),
                          ],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                          '${widget.day.city.tr(context)} highlights'
                              .tr(context),
                          style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: AppColors.navy)),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: _start,
                  child: Container(
                    height: 38,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                        color: AppColors.beige,
                        borderRadius: BorderRadius.circular(12)),
                    child: Row(
                      children: [
                        Icon(Icons.navigation_outlined,
                            size: 16, color: AppColors.navy),
                        SizedBox(width: 8),
                        Text('Start'.tr(context), style: AppTextStyles.button),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // Stops (drag the ☰ handle to reorder)
          Expanded(
            child: ReorderableListView.builder(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              buildDefaultDragHandles: false,
              itemCount: _stops.length,
              onReorderItem: _onReorder,
              itemBuilder: (context, index) => _buildStopRow(index),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStopRow(int index) {
    final TripStop stop = _stops[index];
    final bool hasNext = index < _stops.length - 1;
    final String detail =
        stop.isLunch ? 'Lunch' : Formatters.hours(stop.durationHours);

    return Container(
      key: ValueKey(stop.id), // needed by ReorderableListView
      height: 62,
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          Container(
            width: 24,
            height: 24,
            alignment: Alignment.center,
            decoration: BoxDecoration(
                color: AppColors.navy, borderRadius: BorderRadius.circular(6)),
            child: Text('${index + 1}',
                style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: AppColors.white)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                    PlaceLocalizations.name(
                      stop.place,
                      arabic:
                          Localizations.localeOf(context).languageCode == 'ar',
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.itemTitle.copyWith(fontSize: 12.5)),
                const SizedBox(height: 4),
                RichText(
                  text: TextSpan(
                    style: const TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 9.5,
                        fontWeight: FontWeight.w500),
                    children: [
                      TextSpan(
                          text: '${Formatters.time(stop.startTime)} · ',
                          style: const TextStyle(color: AppColors.textGrey)),
                      TextSpan(
                          text: detail,
                          style: const TextStyle(color: Color(0xFF6C8BB0))),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (hasNext)
            Text('${_legMinutes(index)} min',
                style: const TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFFB07A1E))),
          const SizedBox(width: 12),
          ReorderableDragStartListener(
            index: index,
            child: const Padding(
              padding: EdgeInsets.all(4),
              child: Icon(Icons.menu_rounded, size: 20, color: AppColors.navy),
            ),
          ),
        ],
      ),
    );
  }
}
