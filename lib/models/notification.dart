class NotificationModel {
  final String id;
  final String userId;
  final String type;
  final String? title;
  final String? body;
  final String? link;
  final bool isRead;
  final DateTime? createdAt;

  NotificationModel({
    required this.id,
    required this.userId,
    required this.type,
    this.title,
    this.body,
    this.link,
    this.isRead = false,
    this.createdAt,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id'] ?? '',
      userId: json['userId'] ?? json['user_id'] ?? '',
      type: json['type'] ?? '',
      title: json['title'],
      body: json['body'] ?? json['message'],
      link: json['link'],
      isRead: json['isRead'] ?? json['is_read'] ?? false,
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
      'title': title,
      'body': body,
      'link': link,
      'isRead': isRead,
      'createdAt': createdAt?.toIso8601String(),
    };
  }

  String get typeArabic {
    switch (type) {
      case 'comment':
        return 'تعليق جديد';
      case 'reaction':
        return 'تفاعل جديد';
      case 'appointment':
        return 'موعد';
      case 'appointment_confirmed':
        return 'تأكيد موعد';
      case 'appointment_cancelled':
        return 'إلغاء موعد';
      case 'chat':
        return 'رسالة جديدة';
      case 'system':
        return 'إشعار النظام';
      case 'achievement':
        return 'إنجاز جديد';
      case 'badge':
        return 'شارة جديدة';
      case 'mention':
        return 'إشارة إليك';
      case 'follow':
        return 'متابع جديد';
      default:
        return 'إشعار';
    }
  }

  String get defaultTitle {
    if (title != null && title!.isNotEmpty) return title!;
    switch (type) {
      case 'comment':
        return 'تعليق جديد على منشورك';
      case 'reaction':
        return 'تفاعل جديد على منشورك';
      case 'appointment':
        return 'موعد جديد';
      case 'appointment_confirmed':
        return 'تم تأكيد موعدك';
      case 'appointment_cancelled':
        return 'تم إلغاء الموعد';
      case 'chat':
        return 'رسالة جديدة';
      default:
        return 'إشعار جديد';
    }
  }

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
