import 'package:egypt_explorer/core/place_localizations.dart';
import 'package:egypt_explorer/models/place.dart';
import 'package:flutter_test/flutter_test.dart';

Place _place({
  int id = 1,
  String name = 'The Great Pyramids',
  String city = 'Cairo',
  String location = 'Giza, Cairo',
  String category = 'History',
}) =>
    Place(
      id: id,
      name: name,
      city: city,
      location: location,
      category: category,
      description: 'The last standing wonder of the ancient world.',
      image: 'pyramids.jpg',
      rating: 4.9,
      price: 540,
      durationHours: 2.5,
      openTime: '08:00',
      closeTime: '17:00',
      lat: 29.9792,
      lng: 31.1342,
      isPopular: true,
    );

void main() {
  test('Arabic aliases find places while preserving English search', () {
    final Place pyramids = _place();
    final Place khan = _place(
      id: 5,
      name: 'Khan El Khalili',
      city: 'Cairo',
      location: 'Islamic Cairo',
      category: 'Culture',
    );

    expect(PlaceLocalizations.matchesQuery(pyramids, 'الأهرامات'), isTrue);
    expect(PlaceLocalizations.matchesQuery(pyramids, 'القاهرة'), isTrue);
    expect(PlaceLocalizations.matchesQuery(pyramids, 'history'), isTrue);
    expect(PlaceLocalizations.matchesQuery(khan, 'خان الخليلي'), isTrue);
    expect(PlaceLocalizations.matchesQuery(khan, 'شيخ'), isFalse);
  });

  test('Arabic copy localizes the seeded place fields', () {
    final Place pyramids = _place();

    expect(PlaceLocalizations.name(pyramids, arabic: true), 'أهرامات الجيزة');
    expect(
        PlaceLocalizations.location(pyramids, arabic: true), 'الجيزة، القاهرة');
    expect(PlaceLocalizations.category(pyramids, arabic: true), 'تاريخ');
    expect(PlaceLocalizations.description(pyramids, arabic: true),
        contains('العالم القديم'));
    expect(
        PlaceLocalizations.name(pyramids, arabic: false), 'The Great Pyramids');
  });
}
