class ReputationLog {
  final String id;
  final String userId;
  final String type;
  final int points;
  final String? reason;
  final String? referenceId;
  final DateTime? createdAt;

  ReputationLog({
    required this.id,
    required this.userId,
    required this.type,
    required this.points,
    this.reason,
    this.referenceId,
    this.createdAt,
  });

  factory ReputationLog.fromJson(Map<String, dynamic> json) {
    return ReputationLog(
      id: json['id'] ?? '',
      userId: json['userId'] ?? json['user_id'] ?? '',
      type: json['type'] ?? '',
      points: json['points'] ?? 0,
      reason: json['reason'],
      referenceId: json['referenceId'] ?? json['reference_id'],
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'type': type,
      'points': points,
      'reason': reason,
      'referenceId': referenceId,
      'createdAt': createdAt?.toIso8601String(),
    };
  }

  String get typeArabic {
    switch (type) {
      case 'post_created':
        return 'إنشاء منشور';
      case 'comment_created':
        return 'إضافة تعليق';
      case 'reaction_received':
        return 'تفاعل على المحتوى';
      case 'appointment_completed':
        return 'إكمال موعد';
      case 'login_streak':
        return 'سلسلة تسجيل الدخول';
      case 'badge_earned':
        return 'الحصول على شارة';
      case 'profile_completed':
        return 'إكمال الملف الشخصي';
      case 'helpful_post':
        return 'منشور مفيد';
      case 'support_given':
        return 'تقديم الدعم';
      default:
        return type;
    }
  }

  String get pointsText {
    if (points > 0) return '+$points';
    return points.toString();
  }

  String get timeAgo {
    if (createdAt == null) return '';
    final diff = DateTime.now().difference(createdAt!);
    if (diff.inMinutes < 1) return 'الآن';
    if (diff.inMinutes < 60) return 'منذ ${diff.inMinutes} دقيقة';
    if (diff.inHours < 24) return 'منذ ${diff.inHours} ساعة';
    if (diff.inDays < 7) return 'منذ ${diff.inDays} يوم';
    if (diff.inDays < 30) return 'منذ ${diff.inDays ~/ 7} أسبوع';
    return 'منذ ${diff.inDays ~/ 30} شهر';
  }
}
