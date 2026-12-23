import 'package:egypt_explorer/models/trip.dart';
import 'package:egypt_explorer/models/trip_date_groups.dart';
import 'package:flutter_test/flutter_test.dart';

Trip _trip(int id, DateTime startDate, int days) => Trip(
      id: id,
      title: 'Trip $id',
      destination: 'Luxor',
      startCity: 'Cairo',
      days: days,
      travelers: 2,
      budget: 5000,
      interests: const [],
      totalCost: 0,
      startDate: startDate,
      isSaved: true,
      tripDays: const [],
    );

void main() {
  test('groups trips by their final day and sorts each group by date', () {
    final groups = TripDateGroups.from(
      [
        _trip(1, DateTime(2026, 4, 12), 2), // past
        _trip(2, DateTime(2026, 4, 13), 3), // ends today
        _trip(3, DateTime(2026, 4, 20), 1), // upcoming
        _trip(4, DateTime(2026, 4, 8), 1), // older past
      ],
      today: DateTime(2026, 4, 15, 17),
    );

    expect(groups.upcoming.map((trip) => trip.id), [2, 3]);
    expect(groups.past.map((trip) => trip.id), [1, 4]);
  });
}
