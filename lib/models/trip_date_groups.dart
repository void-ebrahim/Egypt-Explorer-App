import 'trip.dart';

/// Separates saved trips by whether their final day has already passed.
class TripDateGroups {
  final List<Trip> upcoming;
  final List<Trip> past;

  const TripDateGroups({required this.upcoming, required this.past});

  factory TripDateGroups.from(List<Trip> trips, {DateTime? today}) {
    final now = today ?? DateTime.now();
    final dayStart = DateTime(now.year, now.month, now.day);
    final upcoming = <Trip>[];
    final past = <Trip>[];
    for (final trip in trips) {
      final start = trip.startDate;
      final endDate =
          DateTime(start.year, start.month, start.day + trip.days - 1);
      (endDate.isBefore(dayStart) ? past : upcoming).add(trip);
    }
    upcoming.sort((a, b) => a.startDate.compareTo(b.startDate));
    past.sort((a, b) => b.startDate.compareTo(a.startDate));
    return TripDateGroups(upcoming: upcoming, past: past);
  }
}
