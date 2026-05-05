class User {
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

  User({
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
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      userId: json['userId'] ?? json['id'] ?? '',
      email: json['email'] ?? '',
      role: json['role'] ?? '',
      realName: json['realName'] ?? json['real_name'],
      badge: json['badge'],
      reputationScore: json['reputationScore'] ?? json['reputation_score'],
      specialty: json['specialty'],
      avatarUrl: json['avatarUrl'] ?? json['avatar_url'],
      username: json['username'],
      isVerified: json['isVerified'] ?? json['is_verified'],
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
    };
  }

  String get displayName => realName ?? username ?? email.split('@').first;

  bool get isDoctor => role == 'doctor' || role == 'مستشار';

  User copyWith({
    String? userId,
    String? email,
    String? role,
    String? realName,
    String? badge,
    int? reputationScore,
    String? specialty,
    String? avatarUrl,
    String? username,
    bool? isVerified,
  }) {
    return User(
      userId: userId ?? this.userId,
      email: email ?? this.email,
      role: role ?? this.role,
      realName: realName ?? this.realName,
      badge: badge ?? this.badge,
      reputationScore: reputationScore ?? this.reputationScore,
      specialty: specialty ?? this.specialty,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      username: username ?? this.username,
      isVerified: isVerified ?? this.isVerified,
    );
  }
}
