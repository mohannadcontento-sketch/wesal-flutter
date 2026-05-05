class Profile {
  final String userId;
  final String? bio;
  final String? location;
  final String? avatarUrl;
  final String? realName;
  final String? username;
  final String? email;
  final String? role;
  final String? badge;
  final int? reputationScore;
  final int? postCount;
  final int? commentCount;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Profile({
    required this.userId,
    this.bio,
    this.location,
    this.avatarUrl,
    this.realName,
    this.username,
    this.email,
    this.role,
    this.badge,
    this.reputationScore,
    this.postCount,
    this.commentCount,
    this.createdAt,
    this.updatedAt,
  });

  factory Profile.fromJson(Map<String, dynamic> json) {
    return Profile(
      userId: json['userId'] ?? json['user_id'] ?? json['id'] ?? '',
      bio: json['bio'],
      location: json['location'],
      avatarUrl: json['avatarUrl'] ?? json['avatar_url'],
      realName: json['realName'] ?? json['real_name'],
      username: json['username'],
      email: json['email'],
      role: json['role'],
      badge: json['badge'],
      reputationScore: json['reputationScore'] ?? json['reputation_score'] ?? 0,
      postCount: json['postCount'] ?? json['post_count'] ?? 0,
      commentCount: json['commentCount'] ?? json['comment_count'] ?? 0,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'])
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'bio': bio,
      'location': location,
      'avatarUrl': avatarUrl,
      'realName': realName,
      'username': username,
      'email': email,
      'role': role,
      'badge': badge,
      'reputationScore': reputationScore,
      'postCount': postCount,
      'commentCount': commentCount,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }
}
