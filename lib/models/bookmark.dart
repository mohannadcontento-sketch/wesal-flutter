class Bookmark {
  final String id;
  final String userId;
  final String postId;
  final DateTime? createdAt;
  final Map<String, dynamic>? post;

  Bookmark({
    required this.id,
    required this.userId,
    required this.postId,
    this.createdAt,
    this.post,
  });

  factory Bookmark.fromJson(Map<String, dynamic> json) {
    return Bookmark(
      id: json['id'] ?? '',
      userId: json['userId'] ?? json['user_id'] ?? '',
      postId: json['postId'] ?? json['post_id'] ?? '',
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'])
          : null,
      post: json['post'] is Map<String, dynamic> ? json['post'] : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'postId': postId,
      'createdAt': createdAt?.toIso8601String(),
      'post': post,
    };
  }
}
