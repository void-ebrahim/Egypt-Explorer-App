import 'place.dart';

/// A generated / saved trip.
///   Trip  ->  many TripDay  ->  many TripStop  ->  one Place
class Trip {
  final int id;
  final String title; // "Cairo to Luxor"
  final String destination; // what the user typed: "Cairo & Luxor"
  final String startCity;
  final int days;
  final int travelers;
  final int budget; // EGP
  final List<String> interests;
  final int totalCost; // EGP, calculated by the backend
  final DateTime startDate;
  bool isSaved;
  final List<TripDay> tripDays;

  Trip({
    required this.id,
    required this.title,
    required this.destination,
    required this.startCity,
    required this.days,
    required this.travelers,
    required this.budget,
    required this.interests,
    required this.totalCost,
    required this.startDate,
    required this.isSaved,
    required this.tripDays,
  });

  /// Daily budget, used for the "Within budget" check.
  double get budgetPerDay => days == 0 ? 0 : budget / days;

  /// Photo for the hero card = photo of the very first stop.
  String get coverImage {
    for (final day in tripDays) {
      for (final stop in day.stops) {
        if (stop.place.category != 'Food') return stop.place.imagePath;
      }
    }
    return 'assets/images/pyramids.jpg';
  }

  factory Trip.fromJson(Map<String, dynamic> json) {
    final List<TripDay> days = (json['trip_days'] as List? ?? [])
        .map((d) => TripDay.fromJson(d as Map<String, dynamic>))
        .toList()
      ..sort((a, b) => a.dayNumber.compareTo(b.dayNumber));

    return Trip(
      id: json['id'] as int,
      title: json['title'] as String,
      destination: json['destination'] as String,
      startCity: json['start_city'] as String,
      days: json['days'] as int,
      travelers: json['travelers'] as int,
      budget: json['budget'] as int,
      interests: List<String>.from(json['interests'] as List? ?? []),
      totalCost: json['total_cost'] as int,
      startDate: DateTime.parse(json['start_date'] as String),
      isSaved: json['is_saved'] as bool? ?? false,
      tripDays: days,
    );
  }
}

/// One day of a trip ("DAY 1 · Cairo · Ancient Wonders").
class TripDay {
  final int id;
  final int dayNumber;
  final String city;
  final String label; // text in the day tab: "Cairo", "Old Cairo"...
  final String title; // "Ancient Wonders"
  final List<TripStop> stops;

  TripDay({
    required this.id,
    required this.dayNumber,
    required this.city,
    required this.label,
    required this.title,
    required this.stops,
  });

  /// Sum of the cost of all the stops of this day (all travelers).
  int get totalCost => stops.fold(0, (sum, stop) => sum + stop.cost);

  factory TripDay.fromJson(Map<String, dynamic> json) {
    final List<TripStop> stops = (json['trip_stops'] as List? ?? [])
        .map((s) => TripStop.fromJson(s as Map<String, dynamic>))
        .toList()
      ..sort((a, b) => a.position.compareTo(b.position));

    return TripDay(
      id: json['id'] as int,
      dayNumber: json['day_number'] as int,
      city: json['city'] as String,
      label: json['label'] as String,
      title: json['title'] as String,
      stops: stops,
    );
  }
}

/// One stop of a day (a place + a time).
class TripStop {
  final int id;
  int position; // 1, 2, 3... (can change when the user reorders the route)
  String startTime; // "08:00"
  final double durationHours;
  final int cost; // EGP for all travelers
  final String? note; // "Lunch" for restaurants
  final Place place;

  TripStop({
    required this.id,
    required this.position,
    required this.startTime,
    required this.durationHours,
    required this.cost,
    required this.note,
    required this.place,
  });

  bool get isLunch => note == 'Lunch';

  /// "Lunch at 9 Pyramids Lounge" or just "The Great Pyramids".
  String get displayName => isLunch ? 'Lunch at ${place.name}' : place.name;

  factory TripStop.fromJson(Map<String, dynamic> json) {
    return TripStop(
      id: json['id'] as int,
      position: json['position'] as int,
      startTime: json['start_time'] as String,
      durationHours: (json['duration_hours'] as num).toDouble(),
      cost: json['cost'] as int,
      note: json['note'] as String?,
      place: Place.fromJson(json['places'] as Map<String, dynamic>),
    );
  }
}
