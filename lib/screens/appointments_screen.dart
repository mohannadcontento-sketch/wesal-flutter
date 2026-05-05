import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../constants/app_colors.dart';
import 'home_screen.dart';

class AppointmentsScreen extends StatefulWidget {
  const AppointmentsScreen({super.key});

  static const String routeName = '/appointments';

  @override
  State<AppointmentsScreen> createState() => _AppointmentsScreenState();
}

class _AppointmentsScreenState extends State<AppointmentsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isLoading = true;
  String _error = '';

  List<Appointment> _upcoming = [];
  List<Appointment> _completed = [];
  List<Appointment> _cancelled = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadAppointments();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadAppointments() async {
    setState(() => _isLoading = true);
    _error = '';
    try {
      await Future.delayed(const Duration(milliseconds: 800));
      _upcoming = _mockAppointments
          .where((a) => a.status == AppointmentStatus.pending ||
              a.status == AppointmentStatus.confirmed)
          .toList();
      _completed = _mockAppointments
          .where((a) => a.status == AppointmentStatus.completed)
          .toList();
      _cancelled = _mockAppointments
          .where((a) => a.status == AppointmentStatus.cancelled)
          .toList();
    } catch (e) {
      _error = 'حدث خطأ أثناء تحميل المواعيد';
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _cancelAppointment(String appointmentId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'إلغاء الموعد',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: WesalColors.primary,
          ),
        ),
        content: Text(
          'هل أنت متأكد من إلغاء هذا الموعد؟ لا يمكن التراجع عن هذا الإجراء.',
          style: TextStyle(fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(
              'لا، تراجع',
              style: TextStyle(color: Colors.grey.shade600),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text(
              'نعم، إلغاء',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      setState(() {
        final appointment = _upcoming.firstWhere((a) => a.id == appointmentId);
        _upcoming.remove(appointment);
        _cancelled.add(appointment.copyWith(status: AppointmentStatus.cancelled));
      });

      // Switch to cancelled tab
      _tabController.animateTo(2);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم إلغاء الموعد بنجاح'),
          backgroundColor: WesalColors.primary,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _showAppointmentDetail(Appointment appointment) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'تفاصيل الموعد',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: WesalColors.primary,
                  fontSize: 18,
                ),
              ),
              const SizedBox(height: 16),
              _detailRow(Icons.person, 'الطبيب', appointment.doctorName),
              const SizedBox(height: 10),
              _detailRow(Icons.calendar_today, 'التاريخ', appointment.formattedDate),
              const SizedBox(height: 10),
              _detailRow(Icons.access_time, 'الوقت', appointment.time),
              const SizedBox(height: 10),
              _detailRow(Icons.description, 'السبب', appointment.reason),
              const SizedBox(height: 10),
              _detailRow(Icons.info, 'الحالة', appointment.statusArabic),
              const SizedBox(height: 20),
              if (appointment.status == AppointmentStatus.pending ||
                  appointment.status == AppointmentStatus.confirmed)
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      _cancelAppointment(appointment.id);
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                      side: const BorderSide(color: Colors.red),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'إلغاء الموعد',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  Widget _detailRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                value,
                style: const TextStyle(
                  color: WesalColors.primary,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                label,
                style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Icon(icon, color: WesalColors.accent, size: 20),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: WesalColors.warm,
      appBar: AppBar(
        backgroundColor: WesalColors.primary,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'مواعيدي',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_forward, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Column(
        children: [
          // Tab bar
          Container(
            color: Colors.white,
            child: TabBar(
              controller: _tabController,
              labelColor: WesalColors.primary,
              unselectedLabelColor: Colors.grey.shade500,
              indicatorColor: WesalColors.accent,
              indicatorWeight: 3,
              indicatorSize: TabBarIndicatorSize.label,
              tabs: const [
                Tab(text: 'القادمة'),
                Tab(text: 'المكتملة'),
                Tab(text: 'الملغاة'),
              ],
            ),
          ),

          // Tab content
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: WesalColors.accent))
                : _error.isNotEmpty
                    ? _buildErrorState()
                    : TabBarView(
                        controller: _tabController,
                        children: [
                          _buildAppointmentsList(_upcoming, showCancel: true),
                          _buildAppointmentsList(_completed),
                          _buildAppointmentsList(_cancelled),
                        ],
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 48, color: Colors.red),
          const SizedBox(height: 12),
          Text(_error, style: const TextStyle(color: Colors.red)),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _loadAppointments,
            style: ElevatedButton.styleFrom(backgroundColor: WesalColors.accent),
            child: const Text('إعادة المحاولة', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _buildAppointmentsList(
    List<Appointment> appointments, {
    bool showCancel = false,
  }) {
    if (appointments.isEmpty) {
      IconData emptyIcon;
      String emptyMessage;
      final tabIndex = _tabController.index;

      if (tabIndex == 0) {
        emptyIcon = Icons.event_available;
        emptyMessage = 'لا توجد مواعيد قادمة';
      } else if (tabIndex == 1) {
        emptyIcon = Icons.check_circle_outline;
        emptyMessage = 'لا توجد مواعيد مكتملة';
      } else {
        emptyIcon = Icons.cancel_outlined;
        emptyMessage = 'لا توجد مواعيد ملغاة';
      }

      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(emptyIcon, size: 64, color: Colors.grey.shade300),
            const SizedBox(height: 16),
            Text(
              emptyMessage,
              style: TextStyle(fontSize: 15, color: Colors.grey.shade500),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            if (tabIndex == 0)
              ElevatedButton.icon(
                onPressed: () => Navigator.pushNamed(context, '/doctors'),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('حجز موعد جديد'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: WesalColors.accent,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      color: WesalColors.accent,
      onRefresh: _loadAppointments,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        itemCount: appointments.length,
        itemBuilder: (context, index) {
          return _AppointmentCard(
            appointment: appointments[index],
            onTap: () => _showAppointmentDetail(appointments[index]),
            showCancel: showCancel &&
                appointments[index].status == AppointmentStatus.pending,
            onCancel: () => _cancelAppointment(appointments[index].id),
          );
        },
      ),
    );
  }
}

// ─── Appointment Model ───────────────────────────────────────────────────────
enum AppointmentStatus { pending, confirmed, completed, cancelled }

class Appointment {
  final String id;
  final String doctorName;
  final String doctorSpecialty;
  final DateTime date;
  final String time;
  final String reason;
  final AppointmentStatus status;

  const Appointment({
    required this.id,
    required this.doctorName,
    required this.doctorSpecialty,
    required this.date,
    required this.time,
    required this.reason,
    required this.status,
  });

  String get formattedDate => DateFormat('dd/MM/yyyy').format(date);

  String get statusArabic {
    switch (status) {
      case AppointmentStatus.pending:
        return 'قيد الانتظار';
      case AppointmentStatus.confirmed:
        return 'مؤكد';
      case AppointmentStatus.completed:
        return 'مكتمل';
      case AppointmentStatus.cancelled:
        return 'ملغي';
    }
  }

  Color get statusColor {
    switch (status) {
      case AppointmentStatus.pending:
        return Colors.orange;
      case AppointmentStatus.confirmed:
        return Colors.green;
      case AppointmentStatus.completed:
        return Colors.blue;
      case AppointmentStatus.cancelled:
        return Colors.red;
    }
  }

  Color get statusBackgroundColor {
    switch (status) {
      case AppointmentStatus.pending:
        return Colors.orange.shade50;
      case AppointmentStatus.confirmed:
        return Colors.green.shade50;
      case AppointmentStatus.completed:
        return Colors.blue.shade50;
      case AppointmentStatus.cancelled:
        return Colors.red.shade50;
    }
  }

  IconData get statusIcon {
    switch (status) {
      case AppointmentStatus.pending:
        return Icons.schedule;
      case AppointmentStatus.confirmed:
        return Icons.check_circle;
      case AppointmentStatus.completed:
        return Icons.done_all;
      case AppointmentStatus.cancelled:
        return Icons.cancel;
    }
  }

  Appointment copyWith({AppointmentStatus? status}) {
    return Appointment(
      id: id,
      doctorName: doctorName,
      doctorSpecialty: doctorSpecialty,
      date: date,
      time: time,
      reason: reason,
      status: status ?? this.status,
    );
  }
}

// ─── Mock Appointments ───────────────────────────────────────────────────────
final List<Appointment> _mockAppointments = [
  Appointment(
    id: 'a1',
    doctorName: 'د. فاطمة الزهراء',
    doctorSpecialty: 'طب نفسي',
    date: DateTime.now().add(const Duration(days: 2)),
    time: '10:00 ص',
    reason: 'جلسة متابعة علاجية',
    status: AppointmentStatus.confirmed,
  ),
  Appointment(
    id: 'a2',
    doctorName: 'د. محمد القحطاني',
    doctorSpecialty: 'علاج نفسي',
    date: DateTime.now().add(const Duration(days: 5)),
    time: '2:00 م',
    reason: 'استشارة أولية',
    status: AppointmentStatus.pending,
  ),
  Appointment(
    id: 'a3',
    doctorName: 'د. ليلى السالم',
    doctorSpecialty: 'أطفال ونفسية',
    date: DateTime.now().add(const Duration(days: 7)),
    time: '11:00 ص',
    reason: 'تقييم نفسي',
    status: AppointmentStatus.pending,
  ),
  Appointment(
    id: 'a4',
    doctorName: 'د. فاطمة الزهراء',
    doctorSpecialty: 'طب نفسي',
    date: DateTime.now().subtract(const Duration(days: 3)),
    time: '10:00 ص',
    reason: 'جلسة علاجية',
    status: AppointmentStatus.completed,
  ),
  Appointment(
    id: 'a5',
    doctorName: 'د. عبدالله الحربي',
    doctorSpecialty: 'علاج أزمة',
    date: DateTime.now().subtract(const Duration(days: 7)),
    time: '4:00 م',
    reason: 'جلسة دعم نفسي',
    status: AppointmentStatus.completed,
  ),
  Appointment(
    id: 'a6',
    doctorName: 'د. محمد القحطاني',
    doctorSpecialty: 'علاج نفسي',
    date: DateTime.now().subtract(const Duration(days: 10)),
    time: '3:00 م',
    reason: 'استشارة',
    status: AppointmentStatus.cancelled,
  ),
];

// ─── Appointment Card ────────────────────────────────────────────────────────
class _AppointmentCard extends StatelessWidget {
  final Appointment appointment;
  final VoidCallback onTap;
  final bool showCancel;
  final VoidCallback onCancel;

  const _AppointmentCard({
    required this.appointment,
    required this.onTap,
    this.showCancel = false,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GestureDetector(
        onTap: onTap,
        child: Card(
          elevation: 2,
          shadowColor: Colors.black.withOpacity(0.08),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          color: Colors.white,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                // Top row: doctor name + status badge
                Row(
                  children: [
                    // Status badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: appointment.statusBackgroundColor,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: appointment.statusColor.withOpacity(0.3),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            appointment.statusIcon,
                            size: 14,
                            color: appointment.statusColor,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            appointment.statusArabic,
                            style: TextStyle(
                              color: appointment.statusColor,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    // Doctor avatar
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: WesalColors.accentLight,
                      child: Text(
                        appointment.doctorName.length > 2
                            ? appointment.doctorName.substring(0, 2)
                            : appointment.doctorName[0],
                        style: const TextStyle(
                          color: WesalColors.primary,
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    // Doctor name
                    Text(
                      appointment.doctorName,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: WesalColors.primary,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Info row
                Row(
                  children: [
                    // Specialty
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: WesalColors.accentLight,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        appointment.doctorSpecialty,
                        style: const TextStyle(
                          color: WesalColors.accentDark,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const Spacer(),
                    // Time
                    Row(
                      children: [
                        Icon(Icons.access_time,
                            color: Colors.grey.shade400, size: 14),
                        const SizedBox(width: 4),
                        Text(
                          appointment.time,
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 16),
                    // Date
                    Row(
                      children: [
                        Icon(Icons.calendar_today,
                            color: Colors.grey.shade400, size: 14),
                        const SizedBox(width: 4),
                        Text(
                          appointment.formattedDate,
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                // Reason
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        appointment.reason,
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          color: Colors.grey.shade500,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),

                // Cancel button
                if (showCancel) ...[
                  const SizedBox(height: 12),
                  Divider(color: Colors.grey.shade100),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: onCancel,
                      icon: const Icon(Icons.cancel_outlined, size: 16),
                      label: const Text(
                        'إلغاء الموعد',
                        style: TextStyle(fontSize: 13),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red.shade400,
                        side: BorderSide(color: Colors.red.shade200),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 8),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
