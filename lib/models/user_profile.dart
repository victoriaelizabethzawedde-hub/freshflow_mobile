/// Local user profile (no remote backend in v1 — auth is local-only).
class UserProfile {
  final String id;
  final String name;
  final String email;
  final String? avatarPath;
  final Set<String> dietaryPrefs;
  final int householdSize;
  final int mealsCooked;
  final int wasteSavedPercent;
  final int freshStreakDays;
  final DateTime joinedAt;

  UserProfile({
    required this.id,
    required this.name,
    required this.email,
    this.avatarPath,
    Set<String>? dietaryPrefs,
    this.householdSize = 2,
    this.mealsCooked = 0,
    this.wasteSavedPercent = 0,
    this.freshStreakDays = 0,
    required this.joinedAt,
  }) : dietaryPrefs = dietaryPrefs ?? const <String>{};

  UserProfile copyWith({
    String? id,
    String? name,
    String? email,
    String? avatarPath,
    Set<String>? dietaryPrefs,
    int? householdSize,
    int? mealsCooked,
    int? wasteSavedPercent,
    int? freshStreakDays,
    DateTime? joinedAt,
  }) {
    return UserProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      avatarPath: avatarPath ?? this.avatarPath,
      dietaryPrefs: dietaryPrefs ?? this.dietaryPrefs,
      householdSize: householdSize ?? this.householdSize,
      mealsCooked: mealsCooked ?? this.mealsCooked,
      wasteSavedPercent: wasteSavedPercent ?? this.wasteSavedPercent,
      freshStreakDays: freshStreakDays ?? this.freshStreakDays,
      joinedAt: joinedAt ?? this.joinedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        if (avatarPath != null) 'avatarPath': avatarPath,
        'dietaryPrefs': dietaryPrefs.toList(),
        'householdSize': householdSize,
        'mealsCooked': mealsCooked,
        'wasteSavedPercent': wasteSavedPercent,
        'freshStreakDays': freshStreakDays,
        'joinedAt': joinedAt.toIso8601String(),
      };

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      avatarPath: json['avatarPath'] as String?,
      dietaryPrefs:
          (json['dietaryPrefs'] as List<dynamic>? ?? const []).cast<String>().toSet(),
      householdSize: (json['householdSize'] as num?)?.toInt() ?? 2,
      mealsCooked: (json['mealsCooked'] as num?)?.toInt() ?? 0,
      wasteSavedPercent: (json['wasteSavedPercent'] as num?)?.toInt() ?? 0,
      freshStreakDays: (json['freshStreakDays'] as num?)?.toInt() ?? 0,
      joinedAt: DateTime.parse(json['joinedAt'] as String),
    );
  }
}
