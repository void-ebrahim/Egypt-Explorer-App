import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../core/app_text_styles.dart';
import '../../models/trip.dart';
import '../../services/trip_service.dart';
import '../../widgets/common.dart';
import '../plan/manual_trip_editor_screen.dart';
import '../place/place_details_screen.dart';
import '../route/route_map_screen.dart';
import 'widgets/trip_result_sections.dart';

/// Shows a generated (or saved) trip.
///
///   Hero card (title, days, travelers, total)
///   Day tabs  (DAY 1 Cairo | DAY 2 ... )
///   Timeline of the selected day + "Route" link
///   Day estimate + budget check
///   [Edit trip]  [Save trip]
class TripResultScreen extends StatefulWidget {
  final Trip trip;
  final TripPlanWriter? tripPlanWriter;

  const TripResultScreen({super.key, required this.trip, this.tripPlanWriter});

  @override
  State<TripResultScreen> createState() => _TripResultScreenState();
}

class _TripResultScreenState extends State<TripResultScreen> {
  int _selectedDay = 0; // index in trip.tripDays
  bool _isSaving = false;

  Trip get _trip => widget.trip;

  // ---------------------------------------------------------------------------
  // Actions
  // ---------------------------------------------------------------------------

  /// Save / unsave the trip (it then appears in Profile > My trips).
  Future<void> _toggleSave() async {
    setState(() => _isSaving = true);
    try {
      await TripService.instance.setSaved(_trip, !_trip.isSaved);
      if (mounted) {
        showMessage(
            context,
            _trip.isSaved
                ? 'Trip saved to My trips'
                : 'Trip removed from My trips');
      }
    } catch (_) {
      if (mounted) {
        showMessage(context, 'Could not save the trip. Please try again.');
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  /// Opens the editor and saves changes back to this trip.
  Future<void> _editTrip() async {
    final Trip? updated = await Navigator.push<Trip>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            ManualTripEditorScreen(trip: _trip, writer: widget.tripPlanWriter),
      ),
    );
    if (!mounted || updated == null) return;
    await Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => TripResultScreen(
            trip: updated, tripPlanWriter: widget.tripPlanWriter),
      ),
    );
  }

  void _openRoute(TripDay day) {
    Navigator.push(context,
        MaterialPageRoute(builder: (_) => RouteMapScreen(day: day))).then((_) {
      if (mounted) setState(() {}); // the order may have changed
    });
  }

  Future<void> _showMenu() async {
    final String? action = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SheetHandle(),
              const SizedBox(height: 8),
              ListTile(
                leading: const Icon(Icons.map_outlined, color: AppColors.navy),
                title: const Text('View today\'s route',
                    style: AppTextStyles.itemTitle),
                onTap: () => Navigator.pop(context, 'route'),
              ),
              ListTile(
                leading: const Icon(Icons.delete_outline, color: AppColors.red),
                title: Text('Delete trip',
                    style:
                        AppTextStyles.itemTitle.copyWith(color: AppColors.red)),
                onTap: () => Navigator.pop(context, 'delete'),
              ),
            ],
          ),
        ),
      ),
    );

    if (!mounted) return;
    if (action == 'route' && _trip.tripDays.isNotEmpty) {
      _openRoute(_trip.tripDays[_selectedDay]);
    }
    if (action == 'delete') {
      final bool? confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Delete this trip?'),
          content: const Text('This removes the trip and its days and places.'),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel')),
            TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Delete')),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;
      try {
        await TripService.instance.deleteTrip(_trip.id);
        if (mounted) Navigator.pop(context, true); // true = "something changed"
      } catch (_) {
        if (mounted) {
          showMessage(context, 'Could not delete the trip. Please try again.');
        }
      }
    }
  }

  // ---------------------------------------------------------------------------
  // UI
  // ---------------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(),
            Expanded(
              child: _trip.tripDays.isEmpty
                  ? const EmptyView(
                      icon: Icons.event_busy_outlined,
                      title: 'No stops found',
                      message: 'Try a bigger budget or another destination.',
                    )
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                      children: [
                        TripHeroCard(trip: _trip),
                        const SizedBox(height: 16),
                        TripDayTabs(
                          days: _trip.tripDays,
                          selectedIndex: _selectedDay,
                          onSelected: (index) =>
                              setState(() => _selectedDay = index),
                        ),
                        const SizedBox(height: 20),
                        TripDayContent(
                          trip: _trip,
                          day: _trip.tripDays[_selectedDay],
                          onOpenRoute: () =>
                              _openRoute(_trip.tripDays[_selectedDay]),
                          onSelectStop: (stop) => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) =>
                                    PlaceDetailsScreen(place: stop.place)),
                          ),
                        ),
                      ],
                    ),
            ),
            TripResultActions(
              isSaved: _trip.isSaved,
              isSaving: _isSaving,
              onEdit: _editTrip,
              onToggleSave: _toggleSave,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          CircleIconButton(
              icon: Icons.arrow_back, onTap: () => Navigator.pop(context)),
          CircleIconButton(icon: Icons.menu_rounded, onTap: _showMenu),
        ],
      ),
    );
  }
}
