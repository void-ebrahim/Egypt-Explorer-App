enum ManualTripValidationError {
  titleRequired,
  destinationRequired,
  startCityRequired,
  invalidDayCount,
  invalidTravelerCount,
  invalidBudget,
  invalidStartDate,
  invalidStopDay,
  invalidStopTime,
  duplicatePlaceOnDay,
}

class ManualTripStopDraft {
  final int dayNumber;
  final int placeId;
  final String startTime;

  const ManualTripStopDraft(
      {required this.dayNumber,
      required this.placeId,
      required this.startTime});
}

/// User-entered details for a trip before they are saved to Supabase.
class ManualTripDraft {
  final String title;
  final String destination;
  final String startCity;
  final DateTime startDate;
  final int days;
  final int travelers;
  final int budget;
  final List<ManualTripStopDraft> stops;
  final DateTime? existingStartDate;

  const ManualTripDraft({
    required this.title,
    required this.destination,
    required this.startCity,
    required this.startDate,
    required this.days,
    required this.travelers,
    required this.budget,
    this.stops = const [],
    this.existingStartDate,
  });

  DateTime get endDate =>
      DateTime(startDate.year, startDate.month, startDate.day + days - 1);

  ManualTripValidationError? get validationError {
    if (title.trim().isEmpty) {
      return ManualTripValidationError.titleRequired;
    }
    if (destination.trim().isEmpty) {
      return ManualTripValidationError.destinationRequired;
    }
    if (startCity.trim().isEmpty) {
      return ManualTripValidationError.startCityRequired;
    }
    if (days < 1 || days > 14) {
      return ManualTripValidationError.invalidDayCount;
    }
    if (travelers < 1 || travelers > 20) {
      return ManualTripValidationError.invalidTravelerCount;
    }
    if (budget < 0) {
      return ManualTripValidationError.invalidBudget;
    }
    final today = DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);
    final tripStartDate =
        DateTime(startDate.year, startDate.month, startDate.day);
    final existingDate = existingStartDate == null
        ? null
        : DateTime(existingStartDate!.year, existingStartDate!.month,
            existingStartDate!.day);
    final isUnchangedPastTripDate = existingDate != null &&
        existingDate.isBefore(todayDate) &&
        tripStartDate == existingDate;
    if (tripStartDate.isBefore(todayDate) && !isUnchangedPastTripDate) {
      return ManualTripValidationError.invalidStartDate;
    }
    final Set<String> placesPerDay = {};
    for (final stop in stops) {
      if (stop.dayNumber < 1 || stop.dayNumber > days) {
        return ManualTripValidationError.invalidStopDay;
      }
      final List<String> timeParts = stop.startTime.split(':');
      if (timeParts.length != 2) {
        return ManualTripValidationError.invalidStopTime;
      }
      final int? hour = int.tryParse(timeParts[0]);
      final int? minute = int.tryParse(timeParts[1]);
      if (hour == null ||
          minute == null ||
          hour < 0 ||
          hour > 23 ||
          minute < 0 ||
          minute > 59) {
        return ManualTripValidationError.invalidStopTime;
      }
      if (!placesPerDay.add('${stop.dayNumber}:${stop.placeId}')) {
        return ManualTripValidationError.duplicatePlaceOnDay;
      }
    }
    return null;
  }
}
