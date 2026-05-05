class ChatMessage {
  final String id;
  final String roomId;
  final String senderId;
  final String? messageType;
  final String content;
  final String? voiceUrl;
  final int? voiceDuration;
  final bool? isRead;
  final DateTime? createdAt;
  final String? senderName;
  final String? senderBadge;
  final List<String>? attachments;

  ChatMessage({
    required this.id,
    required this.roomId,
    required this.senderId,
    this.messageType,
    required this.content,
    this.voiceUrl,
    this.voiceDuration,
    this.isRead,
    this.createdAt,
    this.senderName,
    this.senderBadge,
    this.attachments,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id'] ?? '',
      roomId: json['roomId'] ?? json['room_id'] ?? '',
      senderId: json['senderId'] ?? json['sender_id'] ?? '',
      messageType: json['messageType'] ?? json['message_type'] ?? 'text',
      content: json['content'] ?? '',
      voiceUrl: json['voiceUrl'] ?? json['voice_url'],
      voiceDuration: json['voiceDuration'] ?? json['voice_duration'],
      isRead: json['isRead'] ?? json['is_read'] ?? false,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'])
          : null,
      senderName: json['senderName'] ?? json['sender_name'],
      senderBadge: json['senderBadge'] ?? json['sender_badge'],
      attachments: json['attachments'] != null
          ? List<String>.from(json['attachments'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'roomId': roomId,
      'senderId': senderId,
      'messageType': messageType,
      'content': content,
      'voiceUrl': voiceUrl,
      'voiceDuration': voiceDuration,
      'isRead': isRead,
      'createdAt': createdAt?.toIso8601String(),
      'senderName': senderName,
      'senderBadge': senderBadge,
      'attachments': attachments,
    };
  }

  bool get isMine => false; // Will be set by the caller based on current user
  bool get isVoice => messageType == 'voice' || messageType == 'audio';
  bool get isImage => messageType == 'image';
  bool get isFile => messageType == 'file';
  bool get isText => messageType == null || messageType == 'text';

  String get timeFormatted {
    if (createdAt == null) return '';
    final hour = createdAt!.hour;
    final minute = createdAt!.minute.toString().padLeft(2, '0');
    if (hour == 0) return '12:$minute ص';
    if (hour < 12) return '$hour:$minute ص';
    if (hour == 12) return '12:$minute م';
    return '${hour - 12}:$minute م';
  }
}
