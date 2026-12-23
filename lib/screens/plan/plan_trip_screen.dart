import 'package:flutter/material.dart';

import '../../core/app_strings.dart';
import '../../core/app_navigation.dart';
import '../../core/app_text_styles.dart';
import '../../core/formatters.dart';
import '../../models/trip.dart';
import '../../services/trip_service.dart';
import '../../widgets/common.dart';
import 'manual_trip_editor_screen.dart';
import 'widgets/trip_planner_sections.dart';
import '../trip/trip_result_screen.dart';

/// The Plan Trip screen (tab 2, the gold button in the middle).
///
/// The user fills the form -> "Generate my trip" ->
/// TripService calls the "generate-trip" Edge Function -> TripResultScreen.
class PlanTripScreen extends StatefulWidget {
  const PlanTripScreen({super.key});

  @override
  State<PlanTripScreen> createState() => _PlanTripScreenState();
}

class _PlanTripScreenState extends State<PlanTripScreen> {
  // ---------------------------------------------------------------------------
  // STATE (the form values)
  // ---------------------------------------------------------------------------
  final TextEditingController _destinationController =
      TextEditingController(text: 'Cairo & Luxor');
  final TextEditingController _budgetController =
      TextEditingController(text: '15,000');

  static const List<String> _allInterests = [
    'History',
    'Nature',
    'Beaches',
    'Adventure',
    'Culture'
  ];
  static const List<String> _cities = [
    'Cairo',
    'Luxor',
    'Aswan',
    'Hurghada',
    'Sharm El Sheikh'
  ];

  int _days = 3;
  int _travelers = 2;
  String _startCity = 'Cairo';
  final Set<String> _interests = {'History', 'Culture'};
  bool _isGenerating = false;

  // ---------------------------------------------------------------------------
  // LIFECYCLE
  // ---------------------------------------------------------------------------
  @override
  void initState() {
    super.initState();
    AppNavigation.tripToEdit.addListener(_fillFromTrip); // "Edit trip" button
    _fillFromTrip();
  }

  @override
  void dispose() {
    AppNavigation.tripToEdit.removeListener(_fillFromTrip);
    _destinationController.dispose();
    _budgetController.dispose();
    super.dispose();
  }

  /// Puts the values of an existing trip back in the form.
  void _fillFromTrip() {
    final Trip? trip = AppNavigation.tripToEdit.value;
    if (trip == null) return;
    setState(() {
      _destinationController.text = trip.destination;
      _budgetController.text = Formatters.number(trip.budget);
      _days = trip.days;
      _travelers = trip.travelers;
      _startCity = trip.startCity;
      _interests
        ..clear()
        ..addAll(trip.interests);
    });
    AppNavigation.tripToEdit.value = null;
  }

  // ---------------------------------------------------------------------------
  // LOGIC
  // ---------------------------------------------------------------------------

  /// "15,000" -> 15000
  int get _budget =>
      int.tryParse(_budgetController.text.replaceAll(RegExp(r'[^0-9]'), '')) ??
      0;

  void _toggleInterest(String interest) {
    setState(() {
      _interests.contains(interest)
          ? _interests.remove(interest)
          : _interests.add(interest);
    });
  }

  Future<void> _pickStartCity() async {
    final String? city = await showOptionsSheet(
      context,
      title: 'Starting city'.tr(context),
      options: _cities,
      selected: _startCity,
    );
    if (city != null && mounted) setState(() => _startCity = city);
  }

  /// Validates the form, asks the server for a trip, then opens the result.
  Future<void> _generate() async {
    if (_destinationController.text.trim().isEmpty) {
      showMessage(context, 'Please tell us where you want to go.');
      return;
    }
    if (_budget < 500) {
      showMessage(context, 'Please enter a budget of at least 500 EGP.');
      return;
    }

    setState(() => _isGenerating = true);
    try {
      final Trip trip = await TripService.instance.generateTrip(
        destination: _destinationController.text.trim(),
        days: _days,
        budget: _budget,
        travelers: _travelers,
        startCity: _startCity,
        interests: _interests.toList(),
      );
      if (!mounted) return;
      Navigator.push(context,
          MaterialPageRoute(builder: (_) => TripResultScreen(trip: trip)));
    } catch (e) {
      if (mounted) {
        showMessage(context, e.toString().replaceFirst('Exception: ', ''));
      }
    } finally {
      if (mounted) setState(() => _isGenerating = false);
    }
  }

  Future<void> _createManually() async {
    final Trip? trip = await Navigator.push<Trip>(
      context,
      MaterialPageRoute(builder: (_) => const ManualTripEditorScreen()),
    );
    if (!mounted || trip == null) return;
    await Navigator.push(context,
        MaterialPageRoute(builder: (_) => TripResultScreen(trip: trip)));
  }

  // ---------------------------------------------------------------------------
  // UI
  // ---------------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        children: [
          const TripPlannerHeader(),
          const SizedBox(height: 20),
          TripPlannerForm(
            destinationController: _destinationController,
            budgetController: _budgetController,
            days: _days,
            travelers: _travelers,
            startCity: _startCity,
            onDecreaseDays: () => setState(() => _days--),
            onIncreaseDays: () => setState(() => _days++),
            onDecreaseTravelers: () => setState(() => _travelers--),
            onIncreaseTravelers: () => setState(() => _travelers++),
            onPickStartCity: _pickStartCity,
            onBudgetChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 22),
          Text('What are you into?'.tr(context), style: AppTextStyles.label),
          const SizedBox(height: 4),
          Text('Choose as many as you like'.tr(context),
              style:
                  AppTextStyles.tiny.copyWith(color: const Color(0xFF6C8BB0))),
          const SizedBox(height: 12),
          TripPlannerInterestPicker(
            interests: _allInterests,
            selected: _interests,
            onToggle: _toggleInterest,
          ),
          const SizedBox(height: 18),
          const TripPlannerSmartPlanningInfo(),
          const SizedBox(height: 18),
          PrimaryButton(
            label: 'Generate my trip'.tr(context),
            icon: Icons.auto_awesome,
            isLoading: _isGenerating,
            onTap: _generate,
          ),
          const SizedBox(height: 10),
          SecondaryButton(
            label: 'Build a trip manually'.tr(context),
            icon: Icons.edit_calendar_outlined,
            onTap: _createManually,
          ),
        ],
      ),
    );
  }
}
