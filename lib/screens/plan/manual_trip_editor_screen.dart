import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../core/app_strings.dart';
import '../../core/app_text_styles.dart';
import '../../core/formatters.dart';
import '../../core/place_localizations.dart';
import '../../models/manual_trip_draft.dart';
import '../../models/place.dart';
import '../../models/trip.dart';
import '../../services/place_service.dart';
import '../../services/trip_service.dart';
import '../../widgets/common.dart';
import '../../widgets/sub_page.dart';
import 'widgets/manual_trip_editor_sections.dart';

/// Builds or edits a dated trip using places from the current catalogue.
class ManualTripEditorScreen extends StatefulWidget {
  final Trip? trip;
  final TripPlanWriter? writer;
  final Future<List<Place>> Function()? loadPlaces;

  const ManualTripEditorScreen(
      {super.key, this.trip, this.writer, this.loadPlaces});

  @override
  State<ManualTripEditorScreen> createState() => _ManualTripEditorScreenState();
}

class _ManualTripEditorScreenState extends State<ManualTripEditorScreen> {
  late final TextEditingController _title;
  late final TextEditingController _destination;
  late final TextEditingController _startCity;
  late final TextEditingController _travelers;
  late final TextEditingController _budget;
  late DateTime _startDate;
  int _days = 3;
  List<Place> _places = [];
  final List<ManualTripStopSelection> _stops = [];
  String? _error;
  String? _placeLoadError;
  bool _loadingPlaces = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final trip = widget.trip;
    _title = TextEditingController(text: trip?.title ?? '');
    _destination = TextEditingController(text: trip?.destination ?? '');
    _startCity = TextEditingController(text: trip?.startCity ?? 'Cairo');
    _travelers = TextEditingController(text: '${trip?.travelers ?? 2}');
    _budget = TextEditingController(text: trip == null ? '' : '${trip.budget}');
    _startDate = trip?.startDate ?? DateTime.now().add(const Duration(days: 1));
    _days = trip?.days ?? 3;
    if (trip != null) {
      for (final day in trip.tripDays) {
        for (final stop in day.stops) {
          _stops.add(ManualTripStopSelection(
              dayNumber: day.dayNumber,
              place: stop.place,
              startTime: stop.startTime));
        }
      }
    }
    _loadPlaces();
  }

  @override
  void dispose() {
    _title.dispose();
    _destination.dispose();
    _startCity.dispose();
    _travelers.dispose();
    _budget.dispose();
    super.dispose();
  }

  Future<void> _loadPlaces() async {
    setState(() {
      _loadingPlaces = true;
      _placeLoadError = null;
    });
    try {
      final places =
          await (widget.loadPlaces ?? PlaceService.instance.fetchPlaces)();
      if (!mounted) return;
      setState(() {
        _places = places;
        _loadingPlaces = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _placeLoadError =
            'Could not load places. Check your connection and try again.';
        _loadingPlaces = false;
      });
    }
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final previousTripDate = widget.trip == null
        ? today
        : DateTime(widget.trip!.startDate.year, widget.trip!.startDate.month,
            widget.trip!.startDate.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: previousTripDate.isBefore(today) ? previousTripDate : today,
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(
          () => _startDate = DateTime(picked.year, picked.month, picked.day));
    }
  }

  Future<void> _addPlace(int dayNumber) async {
    if (_loadingPlaces || _placeLoadError != null) return;
    final place = await showModalBottomSheet<Place>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
      builder: (context) => SafeArea(
        child: SizedBox(
          height: MediaQuery.sizeOf(context).height * 0.72,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(18),
                child: Text(
                    '${'Choose a place for day'.tr(context)} $dayNumber',
                    style: AppTextStyles.pageTitle),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: _places.length,
                  itemBuilder: (context, index) {
                    final candidate = _places[index];
                    final duplicate = _stops.any((stop) =>
                        stop.dayNumber == dayNumber &&
                        stop.place.id == candidate.id);
                    return ListTile(
                      enabled: !duplicate,
                      title: Text(PlaceLocalizations.name(
                        candidate,
                        arabic: Localizations.localeOf(context).languageCode ==
                            'ar',
                      )),
                      subtitle: Text(
                        '${candidate.city.tr(context)} · '
                        '${PlaceLocalizations.category(candidate, arabic: Localizations.localeOf(context).languageCode == 'ar')}',
                      ),
                      trailing: duplicate
                          ? const Icon(Icons.check, color: AppColors.green)
                          : null,
                      onTap: duplicate
                          ? null
                          : () => Navigator.pop(context, candidate),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (!mounted || place == null) return;
    setState(() {
      _stops.add(ManualTripStopSelection(
          dayNumber: dayNumber, place: place, startTime: '09:00'));
      _error = null;
    });
  }

  Future<void> _changeTime(ManualTripStopSelection stop) async {
    final parts = stop.startTime.split(':');
    final selected = await showTimePicker(
      context: context,
      initialTime:
          TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1])),
    );
    if (selected == null || !mounted) return;
    setState(() {
      stop.startTime =
          '${selected.hour.toString().padLeft(2, '0')}:${selected.minute.toString().padLeft(2, '0')}';
    });
  }

  Future<void> _moveStop(ManualTripStopSelection stop) async {
    if (_days < 2) return;
    final day = await showDialog<int>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text('Move to day'.tr(context)),
        children: [
          for (int i = 1; i <= _days; i++)
            SimpleDialogOption(
                onPressed: () => Navigator.pop(context, i),
                child: Text('${'Day'.tr(context)} $i')),
        ],
      ),
    );
    if (day == null || !mounted) return;
    if (day != stop.dayNumber &&
        _stops.any((item) =>
            item != stop &&
            item.dayNumber == day &&
            item.place.id == stop.place.id)) {
      setState(
          () => _error = '${'This place is already on day'.tr(context)} $day.');
      return;
    }
    setState(() {
      stop.dayNumber = day;
      _sortStops();
    });
  }

  void _sortStops() {
    final order = {for (int i = 0; i < _stops.length; i++) _stops[i]: i};
    _stops.sort((a, b) {
      final dayOrder = a.dayNumber.compareTo(b.dayNumber);
      return dayOrder == 0 ? order[a]!.compareTo(order[b]!) : dayOrder;
    });
  }

  void _reorder(ManualTripStopSelection stop, int offset) {
    final dayStops =
        _stops.where((item) => item.dayNumber == stop.dayNumber).toList();
    final index = dayStops.indexOf(stop);
    final target = index + offset;
    if (target < 0 || target >= dayStops.length) return;
    final moved = dayStops.removeAt(index);
    dayStops.insert(target, moved);
    setState(() {
      _stops.removeWhere((item) => item.dayNumber == stop.dayNumber);
      final insertIndex =
          _stops.indexWhere((item) => item.dayNumber > stop.dayNumber);
      _stops.insertAll(
          insertIndex == -1 ? _stops.length : insertIndex, dayStops);
    });
  }

  ManualTripDraft _buildDraft() => ManualTripDraft(
        title: _title.text,
        destination: _destination.text,
        startCity: _startCity.text,
        startDate: _startDate,
        days: _days,
        travelers: int.tryParse(_travelers.text.trim()) ?? 0,
        budget: int.tryParse(_budget.text.replaceAll(',', '').trim()) ?? -1,
        existingStartDate: widget.trip?.startDate,
        stops: [
          for (final stop in _stops)
            ManualTripStopDraft(
                dayNumber: stop.dayNumber,
                placeId: stop.place.id,
                startTime: stop.startTime),
        ],
      );

  String? _validationMessage(ManualTripValidationError? error) =>
      switch (error) {
        ManualTripValidationError.titleRequired =>
          'Enter a trip name.'.tr(context),
        ManualTripValidationError.destinationRequired =>
          'Enter a destination.'.tr(context),
        ManualTripValidationError.startCityRequired =>
          'Enter a starting city.'.tr(context),
        ManualTripValidationError.invalidDayCount =>
          'Trip duration must be between 1 and 14 days.'.tr(context),
        ManualTripValidationError.invalidTravelerCount =>
          'Travelers must be between 1 and 20.'.tr(context),
        ManualTripValidationError.invalidBudget =>
          'Budget cannot be negative.'.tr(context),
        ManualTripValidationError.invalidStartDate =>
          'Trip start date cannot be in the past.'.tr(context),
        ManualTripValidationError.invalidStopDay =>
          'Move every place to a day within this trip.'.tr(context),
        ManualTripValidationError.invalidStopTime =>
          'Choose a valid start time for each place.'.tr(context),
        ManualTripValidationError.duplicatePlaceOnDay =>
          'A place can only appear once on the same day.'.tr(context),
        null => null,
      };

  Future<void> _save() async {
    final draft = _buildDraft();
    final message = _validationMessage(draft.validationError);
    if (message != null) {
      setState(() => _error = message);
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final saved = await (widget.writer ?? TripService.instance)
          .saveTripPlan(draft, tripId: widget.trip?.id);
      if (mounted) Navigator.pop(context, saved);
    } catch (_) {
      if (mounted) {
        setState(() => _error =
            'Could not save this trip. Your changes are still here; try again.'
                .tr(context));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SubPage(
      overline: 'Travel'.tr(context),
      title: (widget.trip == null ? 'Create a trip' : 'Edit trip').tr(context),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
        children: [
          _textField('Trip name', _title, keyName: 'manual-trip-title'),
          const SizedBox(height: 12),
          _textField('Destination', _destination,
              keyName: 'manual-trip-destination'),
          const SizedBox(height: 12),
          _textField('Starting city', _startCity,
              keyName: 'manual-trip-start-city'),
          const SizedBox(height: 14),
          _dateButton(),
          const SizedBox(height: 12),
          ManualTripCounts(
            days: _days,
            travelersController: _travelers,
            budgetController: _budget,
            onDaysChanged: (value) {
              final latestStopDay = _stops.fold<int>(
                0,
                (latest, stop) =>
                    stop.dayNumber > latest ? stop.dayNumber : latest,
              );
              if (value < latestStopDay) {
                setState(() => _error =
                    'Move or remove places from later days before shortening the trip.'
                        .tr(context));
              } else {
                setState(() {
                  _days = value;
                  _error = null;
                });
              }
            },
          ),
          const SizedBox(height: 20),
          Text('Your days'.tr(context), style: AppTextStyles.sectionTitle),
          const SizedBox(height: 8),
          if (_loadingPlaces) const LinearProgressIndicator(minHeight: 2),
          if (_placeLoadError != null)
            Row(
              children: [
                Expanded(
                    child: Text(_placeLoadError!.tr(context),
                        style: const TextStyle(color: AppColors.red))),
                TextButton(
                    onPressed: _loadPlaces, child: Text('Retry'.tr(context))),
              ],
            ),
          for (int day = 1; day <= _days; day++)
            ManualTripDayCard(
              dayNumber: day,
              stops: _stops
                  .where((stop) => stop.dayNumber == day)
                  .toList(growable: false),
              loadingPlaces: _loadingPlaces,
              placesUnavailable: _placeLoadError != null,
              onAddPlace: () => _addPlace(day),
              onReorder: _reorder,
              onChangeTime: (stop) => _changeTime(stop),
              onMoveStop: (stop) => _moveStop(stop),
              onRemoveStop: (stop) => setState(() => _stops.remove(stop)),
            ),
          if (_error != null) ...[
            const SizedBox(height: 10),
            Semantics(
              liveRegion: true,
              child: Text(_error!.tr(context),
                  key: const Key('manual-trip-error'),
                  style: const TextStyle(color: AppColors.red)),
            ),
          ],
          const SizedBox(height: 16),
          PrimaryButton(
            label: (widget.trip == null ? 'Save trip' : 'Save changes')
                .tr(context),
            icon: Icons.save_outlined,
            isLoading: _saving,
            onTap: _save,
          ),
        ],
      ),
    );
  }

  Widget _textField(String label, TextEditingController controller,
      {required String keyName}) {
    return TextField(
      key: Key(keyName),
      controller: controller,
      decoration: InputDecoration(
        labelText: label.tr(context),
        filled: true,
        fillColor: AppColors.beige,
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none),
      ),
    );
  }

  Widget _dateButton() {
    final endDate =
        DateTime(_startDate.year, _startDate.month, _startDate.day + _days - 1);
    return OutlinedButton.icon(
      key: const Key('manual-trip-start-date'),
      onPressed: _pickDate,
      icon: const Icon(Icons.calendar_month_outlined),
      label: Text(
          '${Formatters.shortDate(_startDate)} – ${Formatters.shortDate(endDate)}'),
    );
  }
}
