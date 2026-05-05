class ChatRoom {
  final String id;
  final String? appointmentId;
  final String patientId;
  final String doctorId;
  final String status;
  final String? patientName;
  final String? doctorName;
  final DateTime? createdAt;
  final DateTime? lastMessageAt;
  final String? lastMessage;

  ChatRoom({
    required this.id,
    this.appointmentId,
    required this.patientId,
    required this.doctorId,
    this.status = 'active',
    this.patientName,
    this.doctorName,
    this.createdAt,
    this.lastMessageAt,
    this.lastMessage,
  });

  factory ChatRoom.fromJson(Map<String, dynamic> json) {
    return ChatRoom(
      id: json['id'] ?? '',
      appointmentId: json['appointmentId'] ?? json['appointment_id'],
      patientId: json['patientId'] ?? json['patient_id'] ?? '',
      doctorId: json['doctorId'] ?? json['doctor_id'] ?? '',
      status: json['status'] ?? 'active',
      patientName:
          json['patientName'] ?? json['patient_name'] ?? json['patient']?['realName'],
      doctorName:
          json['doctorName'] ?? json['doctor_name'] ?? json['doctor']?['realName'],
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'])
          : null,
      lastMessageAt: json['lastMessageAt'] != null
          ? DateTime.tryParse(json['lastMessageAt'])
          : null,
      lastMessage: json['lastMessage'] ?? json['last_message'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'appointmentId': appointmentId,
      'patientId': patientId,
      'doctorId': doctorId,
      'status': status,
      'patientName': patientName,
      'doctorName': doctorName,
      'createdAt': createdAt?.toIso8601String(),
      'lastMessageAt': lastMessageAt?.toIso8601String(),
      'lastMessage': lastMessage,
    };
  }

  String get statusArabic {
    switch (status.toLowerCase()) {
      case 'active':
        return 'نشط';
      case 'closed':
        return 'مغلق';
      case 'archived':
        return 'مؤرشف';
      default:
        return status;
    }
  }
}
