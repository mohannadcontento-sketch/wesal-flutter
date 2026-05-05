import 'user.dart';

class Doctor {
  final String userId;
  final String email;
  final String role;
  final String? realName;
  final String? badge;
  final int? reputationScore;
  final String? specialty;
  final String? avatarUrl;
  final String? username;
  final bool? isVerified;
  final double? rating;
  final int? totalReviews;
  final int? appointmentCount;
  final String? bio;
  final String? location;

  Doctor({
    required this.userId,
    required this.email,
    required this.role,
    this.realName,
    this.badge,
    this.reputationScore,
    this.specialty,
    this.avatarUrl,
    this.username,
    this.isVerified,
    this.rating,
    this.totalReviews,
    this.appointmentCount,
    this.bio,
    this.location,
  });

  factory Doctor.fromJson(Map<String, dynamic> json) {
    return Doctor(
      userId: json['userId'] ?? json['id'] ?? '',
      email: json['email'] ?? '',
      role: json['role'] ?? 'doctor',
      realName: json['realName'] ?? json['real_name'] ?? json['name'],
      badge: json['badge'],
      reputationScore: json['reputationScore'] ?? json['reputation_score'] ?? 0,
      specialty: json['specialty'],
      avatarUrl: json['avatarUrl'] ?? json['avatar_url'],
      username: json['username'],
      isVerified: json['isVerified'] ?? json['is_verified'] ?? false,
      rating: (json['rating'] ?? json['avg_rating'])?.toDouble(),
      totalReviews: json['totalReviews'] ?? json['total_reviews'] ?? 0,
      appointmentCount:
          json['appointmentCount'] ?? json['appointment_count'] ?? 0,
      bio: json['bio'],
      location: json['location'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'email': email,
      'role': role,
      'realName': realName,
      'badge': badge,
      'reputationScore': reputationScore,
      'specialty': specialty,
      'avatarUrl': avatarUrl,
      'username': username,
      'isVerified': isVerified,
      'rating': rating,
      'totalReviews': totalReviews,
      'appointmentCount': appointmentCount,
      'bio': bio,
      'location': location,
    };
  }

  factory Doctor.fromUser(User user) {
    return Doctor(
      userId: user.userId,
      email: user.email,
      role: user.role,
      realName: user.realName,
      badge: user.badge,
      reputationScore: user.reputationScore,
      specialty: user.specialty,
      avatarUrl: user.avatarUrl,
      username: user.username,
      isVerified: user.isVerified,
    );
  }

  User toUser() {
    return User(
      userId: userId,
      email: email,
      role: role,
      realName: realName,
      badge: badge,
      reputationScore: reputationScore,
      specialty: specialty,
      avatarUrl: avatarUrl,
      username: username,
      isVerified: isVerified,
    );
  }

  String get displayName => realName ?? username ?? 'طبيب';

  String get ratingText => rating != null ? rating!.toStringAsFixed(1) : '—';

  String get specialtyArabic {
    switch (specialty?.toLowerCase()) {
      case 'psychiatrist':
        return 'طبيب نفسي';
      case 'psychologist':
        return 'أخصائي نفسي';
      case 'therapist':
      case 'counselor':
        return 'معالج نفسي';
      case 'social_worker':
        return 'أخصائي خدمة اجتماعية';
      default:
        return specialty ?? 'متخصص في الصحة النفسية';
    }
  }

  // Convenience aliases used by screens
  String get id => userId;
  String get name => realName ?? username ?? 'طبيب';
  String get nameDisplay => realName ?? username ?? 'طبيب';
  int get patientCount => appointmentCount ?? 0;
  double get ratingValue => rating ?? 0;
  String get specialtyDisplay => specialty ?? '';
  String get badgeDisplay => badge ?? '';
}
