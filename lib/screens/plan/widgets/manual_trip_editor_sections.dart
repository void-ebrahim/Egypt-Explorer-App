import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/app_colors.dart';
import '../../../core/app_strings.dart';
import '../../../core/app_text_styles.dart';
import '../../../core/formatters.dart';
import '../../../core/place_localizations.dart';
import '../../../models/place.dart';

/// Mutable editor-only stop state. The API draft is built when the user saves.
class ManualTripStopSelection {
  int dayNumber;
  final Place place;
  String startTime;

  ManualTripStopSelection({
    required this.dayNumber,
    required this.place,
    required this.startTime,
  });
}

/// Compact trip-wide inputs used by the manual itinerary editor.
class ManualTripCounts extends StatelessWidget {
  final int days;
  final TextEditingController travelersController;
  final TextEditingController budgetController;
  final ValueChanged<int> onDaysChanged;

  const ManualTripCounts({
    super.key,
    required this.days,
    required this.travelersController,
    required this.budgetController,
    required this.onDaysChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: DropdownButtonFormField<int>(
            key: const Key('manual-trip-days'),
            initialValue: days,
            decoration: InputDecoration(labelText: 'Days'.tr(context)),
            items: [
              for (int value = 1; value <= 14; value++)
                DropdownMenuItem(value: value, child: Text('$value'))
            ],
            onChanged: (value) {
              if (value != null) onDaysChanged(value);
            },
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: TextField(
            key: const Key('manual-trip-travelers'),
            controller: travelersController,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: InputDecoration(labelText: 'Travelers'.tr(context)),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: TextField(
            key: const Key('manual-trip-budget'),
            controller: budgetController,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: InputDecoration(labelText: 'Budget · EGP'.tr(context)),
          ),
        ),
      ],
    );
  }
}

/// One itinerary day and its editable stop list.
class ManualTripDayCard extends StatelessWidget {
  final int dayNumber;
  final List<ManualTripStopSelection> stops;
  final bool loadingPlaces;
  final bool placesUnavailable;
  final VoidCallback onAddPlace;
  final void Function(ManualTripStopSelection stop, int offset) onReorder;
  final ValueChanged<ManualTripStopSelection> onChangeTime;
  final ValueChanged<ManualTripStopSelection> onMoveStop;
  final ValueChanged<ManualTripStopSelection> onRemoveStop;

  const ManualTripDayCard({
    super.key,
    required this.dayNumber,
    required this.stops,
    required this.loadingPlaces,
    required this.placesUnavailable,
    required this.onAddPlace,
    required this.onReorder,
    required this.onChangeTime,
    required this.onMoveStop,
    required this.onRemoveStop,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      key: Key('manual-trip-day-$dayNumber'),
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text('${'Day'.tr(context)} $dayNumber',
                    style: AppTextStyles.itemTitle),
              ),
              TextButton.icon(
                key: Key('manual-trip-add-place-$dayNumber'),
                onPressed:
                    loadingPlaces || placesUnavailable ? null : onAddPlace,
                icon: const Icon(Icons.add_location_alt_outlined),
                label: Text('Add place'.tr(context)),
              ),
            ],
          ),
          if (!loadingPlaces && stops.isEmpty)
            Text('No places added yet.'.tr(context),
                style: AppTextStyles.small),
          for (int index = 0; index < stops.length; index++)
            _StopTile(
              stop: stops[index],
              index: index,
              count: stops.length,
              onReorder: onReorder,
              onChangeTime: onChangeTime,
              onMoveStop: onMoveStop,
              onRemoveStop: onRemoveStop,
            ),
        ],
      ),
    );
  }
}

class _StopTile extends StatelessWidget {
  final ManualTripStopSelection stop;
  final int index;
  final int count;
  final void Function(ManualTripStopSelection stop, int offset) onReorder;
  final ValueChanged<ManualTripStopSelection> onChangeTime;
  final ValueChanged<ManualTripStopSelection> onMoveStop;
  final ValueChanged<ManualTripStopSelection> onRemoveStop;

  const _StopTile({
    required this.stop,
    required this.index,
    required this.count,
    required this.onReorder,
    required this.onChangeTime,
    required this.onMoveStop,
    required this.onRemoveStop,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      key: Key('manual-trip-stop-${stop.dayNumber}-${stop.place.id}'),
      contentPadding: EdgeInsets.zero,
      title: Text(
        PlaceLocalizations.name(
          stop.place,
          arabic: Localizations.localeOf(context).languageCode == 'ar',
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(
        '${stop.startTime} · ${stop.place.city.tr(context)} · '
        '${Formatters.money(stop.place.price)} '
        '${'per traveler'.tr(context)}',
      ),
      trailing: Wrap(
        spacing: 0,
        children: [
          IconButton(
            tooltip: 'Move up'.tr(context),
            onPressed: index == 0 ? null : () => onReorder(stop, -1),
            icon: const Icon(Icons.keyboard_arrow_up),
          ),
          IconButton(
            tooltip: 'Move down'.tr(context),
            onPressed: index == count - 1 ? null : () => onReorder(stop, 1),
            icon: const Icon(Icons.keyboard_arrow_down),
          ),
          PopupMenuButton<String>(
            tooltip: 'Stop options'.tr(context),
            onSelected: (action) {
              switch (action) {
                case 'time':
                  onChangeTime(stop);
                case 'move':
                  onMoveStop(stop);
                case 'remove':
                  onRemoveStop(stop);
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                  value: 'time', child: Text('Change time'.tr(context))),
              PopupMenuItem(
                  value: 'move',
                  child: Text('Move to another day'.tr(context))),
              PopupMenuItem(
                  value: 'remove', child: Text('Remove place'.tr(context))),
            ],
          ),
        ],
      ),
    );
  }
}
