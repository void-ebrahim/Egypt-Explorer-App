import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/app_colors.dart';
import '../../core/app_navigation.dart';
import '../../core/app_text_styles.dart';
import '../../core/formatters.dart';
import '../../models/trip.dart';
import '../../services/trip_service.dart';
import '../../widgets/common.dart';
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
  final TextEditingController _destinationController = TextEditingController(text: 'Cairo & Luxor');
  final TextEditingController _budgetController = TextEditingController(text: '15,000');

  static const List<String> _allInterests = ['History', 'Nature', 'Beaches', 'Adventure', 'Culture'];
  static const List<String> _cities = ['Cairo', 'Luxor', 'Aswan', 'Hurghada', 'Sharm El Sheikh'];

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
  int get _budget => int.tryParse(_budgetController.text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;

  void _toggleInterest(String interest) {
    setState(() {
      _interests.contains(interest) ? _interests.remove(interest) : _interests.add(interest);
    });
  }

  Future<void> _pickStartCity() async {
    final String? city = await showOptionsSheet(
      context,
      title: 'Starting city',
      options: _cities,
      selected: _startCity,
    );
    if (city != null) setState(() => _startCity = city);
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
      Navigator.push(context, MaterialPageRoute(builder: (_) => TripResultScreen(trip: trip)));
    } catch (e) {
      if (mounted) showMessage(context, e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _isGenerating = false);
    }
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
          _buildHeader(),
          const SizedBox(height: 20),
          _buildForm(),
          const SizedBox(height: 22),
          const Text('What are you into?', style: AppTextStyles.label),
          const SizedBox(height: 4),
          Text('Choose as many as you like', style: AppTextStyles.tiny.copyWith(color: const Color(0xFF6C8BB0))),
          const SizedBox(height: 12),
          _buildInterests(),
          const SizedBox(height: 18),
          _buildSmartPlanningBox(),
          const SizedBox(height: 18),
          PrimaryButton(
            label: 'Generate my trip',
            icon: Icons.auto_awesome,
            isLoading: _isGenerating,
            onTap: _generate,
          ),
        ],
      ),
    );
  }

  /// Navy sparkle tile + "POWERED BY AI" + "Plan your trip" + subtitle.
  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(color: AppColors.navy, borderRadius: BorderRadius.circular(12)),
              child: const Icon(Icons.auto_awesome, size: 22, color: AppColors.gold),
            ),
            const SizedBox(width: 12),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('POWERED BY AI', style: AppTextStyles.overline),
                SizedBox(height: 2),
                Text('Plan your trip', style: AppTextStyles.pageTitle),
              ],
            ),
          ],
        ),
        const Padding(
          padding: EdgeInsets.only(left: 56, top: 6),
          child: Text("Tell us what you love. We'll handle the details.", style: AppTextStyles.small),
        ),
      ],
    );
  }

  /// The beige box with all the inputs.
  Widget _buildForm() {
    final int perDay = _days == 0 ? 0 : (_budget / _days).round();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.beige, borderRadius: BorderRadius.circular(18)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Where?
          const Text('Where do you want to go?', style: AppTextStyles.label),
          const SizedBox(height: 10),
          AppTextField(
            controller: _destinationController,
            hint: 'Cairo & Luxor',
            icon: Icons.location_on_outlined,
          ),
          const SizedBox(height: 18),

          // Duration
          const Text('Trip duration', style: AppTextStyles.label),
          const SizedBox(height: 10),
          Row(
            children: [
              _StepButton(icon: Icons.remove, onTap: _days > 1 ? () => setState(() => _days--) : null),
              Expanded(
                child: Column(
                  children: [
                    Text(_days == 1 ? '1 day' : '$_days days', style: AppTextStyles.itemTitle),
                    const SizedBox(height: 2),
                    Text(_days - 1 == 1 ? '1 night' : '${_days - 1} nights', style: AppTextStyles.tiny),
                  ],
                ),
              ),
              _StepButton(icon: Icons.add, onTap: _days < 14 ? () => setState(() => _days++) : null),
            ],
          ),
          const SizedBox(height: 18),

          // Budget
          const Text('Your total budget', style: AppTextStyles.label),
          const SizedBox(height: 10),
          AppTextField(
            controller: _budgetController,
            hint: '15,000',
            icon: Icons.account_balance_wallet_outlined,
            keyboardType: TextInputType.number,
            onChanged: (_) => setState(() {}), // refresh "per day"
            suffix: const Text('EGP', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.navy)),
          ),
          const SizedBox(height: 6),
          Align(
            alignment: Alignment.centerRight,
            child: Text('≈ ${Formatters.number(perDay)} EGP per day', style: AppTextStyles.tiny),
          ),
          const SizedBox(height: 10),

          // Travelers + Starting city
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Travelers', style: AppTextStyles.label),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 44,
                      child: Row(
                        children: [
                          _StepButton(
                              icon: Icons.remove,
                              onTap: _travelers > 1 ? () => setState(() => _travelers--) : null),
                          const Spacer(),
                          const Icon(Icons.people_outline, size: 18, color: AppColors.navy),
                          const SizedBox(width: 6),
                          Text('$_travelers', style: AppTextStyles.itemTitle),
                          const Spacer(),
                          _StepButton(
                              icon: Icons.add,
                              onTap: _travelers < 20 ? () => setState(() => _travelers++) : null),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Starting city', style: AppTextStyles.label),
                    const SizedBox(height: 10),
                    GestureDetector(
                      onTap: _pickStartCity,
                      child: Container(
                        height: 44,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: BoxDecoration(color: AppColors.white, borderRadius: BorderRadius.circular(14)),
                        child: Row(
                          children: [
                            const Icon(Icons.my_location, size: 18, color: AppColors.gold),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(_startCity,
                                  maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTextStyles.input),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Multi-select chips. Selected = navy with a check mark.
  Widget _buildInterests() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final interest in _allInterests)
          GestureDetector(
            onTap: () => _toggleInterest(interest),
            child: Container(
              height: 34,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: _interests.contains(interest) ? AppColors.navy : AppColors.beige,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_interests.contains(interest)) ...[
                    const Icon(Icons.check, size: 14, color: AppColors.white),
                    const SizedBox(width: 6),
                  ],
                  Text(
                    interest,
                    style: AppTextStyles.chip.copyWith(
                      color: _interests.contains(interest) ? AppColors.white : AppColors.chipText,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildSmartPlanningBox() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: AppColors.beige, borderRadius: BorderRadius.circular(14)),
      child: const Row(
        children: [
          Icon(Icons.auto_awesome_outlined, size: 20, color: AppColors.gold),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Smart planning', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: AppColors.navy)),
                SizedBox(height: 2),
                Text('Your route adapts to opening hours, distance, and budget.',
                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.w500, color: AppColors.chipText)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// White square "-" / "+" button. Greyed out when [onTap] is null.
class _StepButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;

  const _StepButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        if (onTap == null) return;
        HapticFeedback.selectionClick();
        onTap!();
      },
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(color: AppColors.white, borderRadius: BorderRadius.circular(10)),
        child: Icon(icon, size: 18, color: onTap == null ? AppColors.border : AppColors.navy),
      ),
    );
  }
}
