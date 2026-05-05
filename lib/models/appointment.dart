class Appointment {
  final String id;
  final String patientId;
  final String doctorId;
  final String doctorName;
  final String? doctorSpecialty;
  final DateTime appointmentDate;
  final String? reason;
  final String status;
  final String? chatRoomId;
  final DateTime? createdAt;
  final String? patientName;

  Appointment({
    required this.id,
    required this.patientId,
    required this.doctorId,
    this.doctorName = '',
    this.doctorSpecialty,
    required this.appointmentDate,
    this.reason,
    this.status = 'pending',
    this.chatRoomId,
    this.createdAt,
    this.patientName,
  });

  factory Appointment.fromJson(Map<String, dynamic> json) {
    return Appointment(
      id: json['id'] ?? '',
      patientId: json['patientId'] ?? json['patient_id'] ?? '',
      doctorId: json['doctorId'] ?? json['doctor_id'] ?? '',
      doctorName: json['doctorName'] ?? json['doctor_name'] ?? json['doctor']?['realName'] ?? '',
      doctorSpecialty:
          json['doctorSpecialty'] ?? json['doctor_specialty'] ?? json['doctor']?['specialty'],
      appointmentDate: json['appointmentDate'] != null
          ? DateTime.parse(json['appointmentDate'])
          : (json['appointment_date'] != null
              ? DateTime.parse(json['appointment_date'])
              : DateTime.now()),
      reason: json['reason'],
      status: json['status'] ?? 'pending',
      chatRoomId: json['chatRoomId'] ?? json['chat_room_id'],
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'])
          : null,
      patientName:
          json['patientName'] ?? json['patient_name'] ?? json['patient']?['realName'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'patientId': patientId,
      'doctorId': doctorId,
      'doctorName': doctorName,
      'doctorSpecialty': doctorSpecialty,
      'appointmentDate': appointmentDate.toIso8601String(),
      'reason': reason,
      'status': status,
      'chatRoomId': chatRoomId,
      'createdAt': createdAt?.toIso8601String(),
      'patientName': patientName,
    };
  }

  String get statusArabic {
    switch (status.toLowerCase()) {
      case 'pending':
        return 'قيد الانتظار';
      case 'confirmed':
        return 'مؤكد';
      case 'cancelled':
        return 'ملغي';
      case 'completed':
        return 'مكتمل';
      case 'in_progress':
        return 'قيد التنفيذ';
      default:
        return status;
    }
  }

  bool get isActive => status.toLowerCase() == 'confirmed' || status.toLowerCase() == 'in_progress';

  String get formattedDate {
    final months = [
      'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو',
      'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر'
    ];
    return '${appointmentDate.day} ${months[appointmentDate.month - 1]} ${appointmentDate.year}';
  }

  String get formattedTime {
    final hour = appointmentDate.hour;
    final minute = appointmentDate.minute.toString().padLeft(2, '0');
    if (hour == 0) return '12:$minute صباحاً';
    if (hour < 12) return '$hour:$minute صباحاً';
    if (hour == 12) return '12:$minute مساءً';
    return '${hour - 12}:$minute مساءً';
  }
}
