import 'package:egypt_explorer/models/manual_trip_draft.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  ManualTripDraft draft({
    String title = 'Family holiday',
    String destination = 'Luxor',
    String startCity = 'Cairo',
    DateTime? startDate,
    int days = 3,
    int travelers = 2,
    int budget = 12000,
    DateTime? existingStartDate,
    List<ManualTripStopDraft> stops = const [],
  }) {
    return ManualTripDraft(
      title: title,
      destination: destination,
      startCity: startCity,
      startDate: startDate ?? DateTime(2027, 1, 10),
      days: days,
      travelers: travelers,
      budget: budget,
      existingStartDate: existingStartDate,
      stops: stops,
    );
  }

  test('manual trip end date counts the start date as the first day', () {
    expect(draft(startDate: DateTime(2027, 1, 10), days: 3).endDate,
        DateTime(2027, 1, 12));
  });

  test('manual trip end date crosses month and leap-day boundaries correctly',
      () {
    expect(draft(startDate: DateTime(2028, 2, 28), days: 3).endDate,
        DateTime(2028, 3, 1));
  });

  test('rejects a blank destination after trimming whitespace', () {
    expect(draft(destination: '   ').validationError,
        ManualTripValidationError.destinationRequired);
  });

  test('rejects trip lengths outside the database limit', () {
    expect(draft(days: 0).validationError,
        ManualTripValidationError.invalidDayCount);
    expect(draft(days: 15).validationError,
        ManualTripValidationError.invalidDayCount);
  });

  test('rejects traveler counts outside the database limit', () {
    expect(draft(travelers: 0).validationError,
        ManualTripValidationError.invalidTravelerCount);
    expect(draft(travelers: 21).validationError,
        ManualTripValidationError.invalidTravelerCount);
  });

  test('rejects negative budgets and permits a zero budget', () {
    expect(draft(budget: -1).validationError,
        ManualTripValidationError.invalidBudget);
    expect(draft(budget: 0).validationError, isNull);
  });

  test(
      'rejects a past start date but allows an existing past trip to be edited',
      () {
    final today = DateTime.now();
    final yesterday = DateTime(today.year, today.month, today.day - 1);
    expect(draft(startDate: yesterday).validationError,
        ManualTripValidationError.invalidStartDate);
    expect(
      draft(startDate: yesterday, existingStartDate: yesterday).validationError,
      isNull,
    );
    expect(
      draft(startDate: DateTime(today.year, today.month, today.day))
          .validationError,
      isNull,
    );
  });

  test('rejects a blank trip title and city', () {
    expect(draft(title: ' ').validationError,
        ManualTripValidationError.titleRequired);
    expect(draft(startCity: '').validationError,
        ManualTripValidationError.startCityRequired);
  });

  test('rejects a stop scheduled outside the trip days', () {
    expect(
      draft(stops: const [
        ManualTripStopDraft(dayNumber: 4, placeId: 42, startTime: '09:00')
      ]).validationError,
      ManualTripValidationError.invalidStopDay,
    );
  });

  test('rejects invalid stop times', () {
    expect(
      draft(stops: const [
        ManualTripStopDraft(dayNumber: 1, placeId: 42, startTime: '25:00')
      ]).validationError,
      ManualTripValidationError.invalidStopTime,
    );
  });

  test('rejects the same place twice in one day but allows it on another day',
      () {
    expect(
      draft(stops: const [
        ManualTripStopDraft(dayNumber: 1, placeId: 42, startTime: '09:00'),
        ManualTripStopDraft(dayNumber: 1, placeId: 42, startTime: '12:00'),
      ]).validationError,
      ManualTripValidationError.duplicatePlaceOnDay,
    );
    expect(
      draft(stops: const [
        ManualTripStopDraft(dayNumber: 1, placeId: 42, startTime: '09:00'),
        ManualTripStopDraft(dayNumber: 2, placeId: 42, startTime: '12:00'),
      ]).validationError,
      isNull,
    );
  });
}
