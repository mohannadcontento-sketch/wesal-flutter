class Comment {
  final String id;
  final String postId;
  final String authorId;
  final String? authorDisplay;
  final String? authorBadge;
  final String? parentId;
  final String content;
  final DateTime? createdAt;
  final List<String>? myReactions;
  final int? reactionCount;
  final List<Comment>? replies;

  Comment({
    required this.id,
    required this.postId,
    required this.authorId,
    this.authorDisplay,
    this.authorBadge,
    this.parentId,
    required this.content,
    this.createdAt,
    this.myReactions,
    this.reactionCount,
    this.replies,
  });

  factory Comment.fromJson(Map<String, dynamic> json) {
    return Comment(
      id: json['id'] ?? '',
      postId: json['postId'] ?? json['post_id'] ?? '',
      authorId: json['authorId'] ?? json['author_id'] ?? '',
      authorDisplay: json['authorDisplay'] ?? json['author_display'],
      authorBadge: json['authorBadge'] ?? json['author_badge'],
      parentId: json['parentId'] ?? json['parent_id'],
      content: json['content'] ?? '',
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'])
          : null,
      myReactions: json['myReactions'] != null
          ? List<String>.from(json['myReactions'])
          : null,
      reactionCount: json['reactionCount'] ?? json['reaction_count'] ?? 0,
      replies: json['replies'] != null
          ? (json['replies'] as List).map((e) => Comment.fromJson(e)).toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'postId': postId,
      'authorId': authorId,
      'authorDisplay': authorDisplay,
      'authorBadge': authorBadge,
      'parentId': parentId,
      'content': content,
      'createdAt': createdAt?.toIso8601String(),
      'myReactions': myReactions,
      'reactionCount': reactionCount,
      'replies': replies?.map((e) => e.toJson()).toList(),
    };
  }

  bool get isReply => parentId != null;

  String get timeAgo {
    if (createdAt == null) return '';
    final diff = DateTime.now().difference(createdAt!);
    if (diff.inMinutes < 1) return 'الآن';
    if (diff.inMinutes < 60) return 'منذ ${diff.inMinutes} دقيقة';
    if (diff.inHours < 24) return 'منذ ${diff.inHours} ساعة';
    if (diff.inDays < 7) return 'منذ ${diff.inDays} يوم';
    return 'منذ ${diff.inDays ~/ 7} أسبوع';
  }
}
