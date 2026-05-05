class Post {
  final String id;
  final String authorId;
  final String? authorDisplay;
  final String? authorBadge;
  final String? authorRole;
  final String? title;
  final String content;
  final List<String>? moods;
  final String? section;
  final int? commentCount;
  final int? reactionCount;
  final DateTime? createdAt;
  final List<String>? myReactions;
  final bool? isAnonymous;
  final bool? isBookmarked;

  Post({
    required this.id,
    required this.authorId,
    this.authorDisplay,
    this.authorBadge,
    this.authorRole,
    this.title,
    required this.content,
    this.moods,
    this.section,
    this.commentCount,
    this.reactionCount,
    this.createdAt,
    this.myReactions,
    this.isAnonymous,
    this.isBookmarked,
  });

  factory Post.fromJson(Map<String, dynamic> json) {
    return Post(
      id: json['id'] ?? '',
      authorId: json['authorId'] ?? json['author_id'] ?? '',
      authorDisplay: json['authorDisplay'] ?? json['author_display'],
      authorBadge: json['authorBadge'] ?? json['author_badge'],
      authorRole: json['authorRole'] ?? json['author_role'],
      title: json['title'],
      content: json['content'] ?? '',
      moods: json['moods'] != null ? List<String>.from(json['moods']) : null,
      section: json['section'],
      commentCount: json['commentCount'] ?? json['comment_count'] ?? 0,
      reactionCount: json['reactionCount'] ?? json['reaction_count'] ?? 0,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'])
          : null,
      myReactions: json['myReactions'] != null
          ? List<String>.from(json['myReactions'])
          : null,
      isAnonymous: json['isAnonymous'] ?? json['is_anonymous'] ?? false,
      isBookmarked: json['isBookmarked'] ?? json['is_bookmarked'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'authorId': authorId,
      'authorDisplay': authorDisplay,
      'authorBadge': authorBadge,
      'authorRole': authorRole,
      'title': title,
      'content': content,
      'moods': moods,
      'section': section,
      'commentCount': commentCount,
      'reactionCount': reactionCount,
      'createdAt': createdAt?.toIso8601String(),
      'myReactions': myReactions,
      'isAnonymous': isAnonymous,
      'isBookmarked': isBookmarked,
    };
  }

  String get displayAuthor {
    if (isAnonymous == true) return 'مجهول';
    return authorDisplay ?? 'مستخدم';
  }

  String get timeAgo {
    if (createdAt == null) return '';
    final diff = DateTime.now().difference(createdAt!);
    if (diff.inMinutes < 1) return 'الآن';
    if (diff.inMinutes < 60) return 'منذ ${diff.inMinutes} دقيقة';
    if (diff.inHours < 24) return 'منذ ${diff.inHours} ساعة';
    if (diff.inDays < 7) return 'منذ ${diff.inDays} يوم';
    if (diff.inDays < 30) return 'منذ ${diff.inDays ~/ 7} أسبوع';
    if (diff.inDays < 365) return 'منذ ${diff.inDays ~/ 30} شهر';
    return 'منذ ${diff.inDays ~/ 365} سنة';
  }

  // Convenience aliases used by screens
  String get authorName => authorDisplay ?? displayAuthor;
  List<String> get moodTags => moods ?? [];
  int get likes => reactionCount ?? 0;
  int get comments => commentCount ?? 0;
  bool get isAnon => isAnonymous == true;
}
