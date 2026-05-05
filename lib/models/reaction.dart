class Reaction {
  final String id;
  final String postId;
  final String userId;
  final String type;
  final DateTime? createdAt;

  Reaction({
    required this.id,
    required this.postId,
    required this.userId,
    required this.type,
    this.createdAt,
  });

  factory Reaction.fromJson(Map<String, dynamic> json) {
    return Reaction(
      id: json['id'] ?? '',
      postId: json['postId'] ?? json['post_id'] ?? '',
      userId: json['userId'] ?? json['user_id'] ?? '',
      type: json['type'] ?? '',
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'postId': postId,
      'userId': userId,
      'type': type,
      'createdAt': createdAt?.toIso8601String(),
    };
  }

  String get typeEmoji {
    switch (type) {
      case 'like':
        return '❤️';
      case 'support':
        return '🤝';
      case 'empathy':
        return '💜';
      case 'prayer':
        return '🤲';
      case 'hug':
        return '🤗';
      case 'encourage':
        return '💪';
      default:
        return '❤️';
    }
  }

  String get typeArabic {
    switch (type) {
      case 'like':
        return 'إعجاب';
      case 'support':
        return 'دعم';
      case 'empathy':
        return 'تعاطف';
      case 'prayer':
        return 'دعاء';
      case 'hug':
        return 'عناق';
      case 'encourage':
        return 'تشجيع';
      default:
        return 'تفاعل';
    }
  }
}
