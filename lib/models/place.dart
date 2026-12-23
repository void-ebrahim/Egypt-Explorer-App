/// One place / experience (a row of the "places" table).
class Place {
  final int id;
  final String name;
  final String
      city; // Cairo, Luxor, Aswan, Red Sea  (used by the Explore chips)
  final String location; // "Giza, Cairo"
  final String
      category; // History, Culture, Museum, Nature, Beach, Adventure, Food
  final String description;
  final String image; // file name inside assets/images/
  final double rating;
  final int price; // EGP per person
  final double durationHours;
  final String openTime; // "08:00"
  final String closeTime; // "17:00"
  final double lat;
  final double lng;
  final bool isPopular;

  const Place({
    required this.id,
    required this.name,
    required this.city,
    required this.location,
    required this.category,
    required this.description,
    required this.image,
    required this.rating,
    required this.price,
    required this.durationHours,
    required this.openTime,
    required this.closeTime,
    required this.lat,
    required this.lng,
    required this.isPopular,
  });

  /// Full path of the photo inside the app.
  String get imagePath => 'assets/images/$image';

  /// Converts one JSON row coming from Supabase into a Place object.
  factory Place.fromJson(Map<String, dynamic> json) {
    return Place(
      id: json['id'] as int,
      name: json['name'] as String,
      city: json['city'] as String,
      location: json['location'] as String,
      category: json['category'] as String,
      description: json['description'] as String? ?? '',
      image: json['image'] as String,
      rating: (json['rating'] as num).toDouble(),
      price: json['price'] as int,
      durationHours: (json['duration_hours'] as num).toDouble(),
      openTime: json['open_time'] as String,
      closeTime: json['close_time'] as String,
      lat: (json['lat'] as num).toDouble(),
      lng: (json['lng'] as num).toDouble(),
      isPopular: json['is_popular'] as bool? ?? false,
    );
  }
}
