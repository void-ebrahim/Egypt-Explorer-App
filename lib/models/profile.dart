/// The signed-in user's profile (a row of the "profiles" table).
class Profile {
  final String id;
  final String fullName;
  final String email;
  final String language;
  final String currency;
  final bool notificationsEnabled;
  final DateTime createdAt;

  const Profile({
    required this.id,
    required this.fullName,
    required this.email,
    required this.language,
    required this.currency,
    required this.notificationsEnabled,
    required this.createdAt,
  });

  /// "Ahmed Sayed" -> "Ahmed"
  String get firstName {
    final String first = fullName.trim().split(' ').first;
    return first.isEmpty ? 'Traveler' : first;
  }

  factory Profile.fromJson(Map<String, dynamic> json) {
    return Profile(
      id: json['id'] as String,
      fullName: json['full_name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      language: json['language'] as String? ?? 'English',
      currency: json['currency'] as String? ?? 'EGP',
      notificationsEnabled: json['notifications_enabled'] as bool? ?? true,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }
}

/// The three numbers shown under the profile card.
class ProfileStats {
  final int trips;
  final int favorites;
  final int placesVisited;

  const ProfileStats(
      {this.trips = 0, this.favorites = 0, this.placesVisited = 0});
}
