import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../models/doctor.dart';
import '../services/api_service.dart';
import 'appointments_screen.dart';

class DoctorDetailScreen extends StatefulWidget {
  final String doctorId;

  const DoctorDetailScreen({super.key, required this.doctorId});

  static const String routeName = '/doctor-detail';

  @override
  State<DoctorDetailScreen> createState() => _DoctorDetailScreenState();
}

class _DoctorDetailScreenState extends State<DoctorDetailScreen> {
  bool _isLoading = true;
  String _error = '';
  Doctor? _doctor;
  bool _isBookmarked = false;

  @override
  void initState() {
    super.initState();
    _loadDoctor();
  }

  Future<void> _loadDoctor() async {
    setState(() => _isLoading = true);
    _error = '';
    try {
      final api = ApiService();
      final doctors = await api.fetchDoctors();
      final found = doctors.cast<Doctor?>().firstWhere(
            (d) => d?.id == widget.doctorId,
            orElse: () => null,
          );
      _doctor = found;
    } catch (e) {
      _error = 'حدث خطأ أثناء تحميل بيانات الطبيب';
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _navigateToBooking() {
    Navigator.pushNamed(
      context,
      AppointmentsScreen.routeName,
      arguments: _doctor,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: WesalColors.warm,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: CircleAvatar(
            backgroundColor: WesalColors.primary.withOpacity(0.7),
            child: const Icon(Icons.arrow_forward, color: Colors.white),
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: CircleAvatar(
              backgroundColor: Colors.white,
              child: IconButton(
                icon: Icon(
                  _isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                  color: _isBookmarked ? Colors.amber : Colors.grey.shade600,
                ),
                onPressed: () => setState(() => _isBookmarked = !_isBookmarked),
              ),
            ),
          ),
        ],
      ),
      extendBodyBehindAppBar: true,
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: WesalColors.accent))
          : _error.isNotEmpty
              ? _buildErrorState()
              : _doctor == null
                  ? _buildNotFoundState()
                  : _buildContent(),
      bottomNavigationBar: _doctor != null
          ? _buildBottomButton()
          : null,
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
            onPressed: _loadDoctor,
            style: ElevatedButton.styleFrom(backgroundColor: WesalColors.accent),
            child: const Text('إعادة المحاولة', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _buildNotFoundState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.person_off, size: 64, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          Text('الطبيب غير موجود', style: TextStyle(color: Colors.grey.shade500, fontSize: 16)),
        ],
      ),
    );
  }

  Widget _buildContent() {
    final doctor = _doctor!;

    return SingleChildScrollView(
      child: Column(
        children: [
          // Header with gradient background
          _buildHeader(doctor),

          const SizedBox(height: 16),

          // Stats row
          _buildStats(doctor),

          const SizedBox(height: 20),

          // About section
          _buildAboutSection(doctor),

          const SizedBox(height: 16),

          // Available times
          _buildAvailableTimes(),

          const SizedBox(height: 16),

          // Reviews section
          _buildReviews(),

          const SizedBox(height: 24),
        ],
      ),
    );
  }

  // ── Header ──────────────────────────────────────────────────────────
  Widget _buildHeader(Doctor doctor) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            WesalColors.primary,
            WesalColors.secondary,
          ],
        ),
        borderRadius: const BorderRadius.vertical(
          bottom: Radius.circular(28),
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
          child: Column(
            children: [
              // Avatar
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 3),
                ),
                child: Center(
                  child: Text(
                    doctor.nameDisplay.length > 2
                        ? doctor.nameDisplay.substring(0, 2)
                        : doctor.nameDisplay[0],
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 32,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Name
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    doctor.nameDisplay,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 22,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade400,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.verified,
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 6),

              // Specialty
              Text(
                doctor.specialtyDisplay,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.85),
                  fontSize: 15,
                ),
              ),

              const SizedBox(height: 10),

              // Rating
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.star, color: Colors.amber, size: 20),
                  const SizedBox(width: 4),
                  Text(
                    doctor.ratingValue.toStringAsFixed(1),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '(${doctor.patientCount} تقييم)',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.7),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 10),

              // Badge
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.3),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.workspace_premium,
                        color: Colors.amber, size: 16),
                    const SizedBox(width: 6),
                    Text(
                      doctor.badgeDisplay,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Stats ───────────────────────────────────────────────────────────
  Widget _buildStats(Doctor doctor) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: _StatCard(
              icon: Icons.people,
              iconColor: WesalColors.accent,
              value: '${doctor.patientCount}',
              label: 'عدد المرضى',
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _StatCard(
              icon: Icons.star,
              iconColor: Colors.amber,
              value: doctor.ratingValue.toStringAsFixed(1),
              label: 'التقييم',
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _StatCard(
              icon: Icons.verified_user,
              iconColor: Colors.green,
              value: '95%',
              label: 'السمعة',
            ),
          ),
        ],
      ),
    );
  }

  // ── About Section ───────────────────────────────────────────────────
  Widget _buildAboutSection(Doctor doctor) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Card(
        elevation: 2,
        shadowColor: Colors.black.withOpacity(0.06),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        color: Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Text(
                'نبذة عن الطبيب',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: WesalColors.primary,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'د. ${doctor.nameDisplay} هو أخصائي ${doctor.specialtyDisplay} مع خبرة تزيد عن 10 سنوات في مجال الصحة النفسية. حاصل على البورد العربي في الطب النفسي وعضو في الجمعية السعودية للطب النفسي.',
                textDirection: TextDirection.rtl,
                style: TextStyle(
                  color: WesalColors.primary.withOpacity(0.8),
                  fontSize: 13,
                  height: 1.7,
                ),
              ),
              const SizedBox(height: 12),

              // Info rows
              _infoRow(Icons.school, 'التعليم', 'بكالوريوس طب - جامعة الملك سعود'),
              const SizedBox(height: 8),
              _infoRow(Icons.language, 'اللغات', 'العربية، الإنجليزية'),
              const SizedBox(height: 8),
              _infoRow(Icons.location_on, 'الموقع', 'الرياض، المملكة العربية السعودية'),
            ],
          ),
        ),
      ),
    );
  }

  // ── Available Times ─────────────────────────────────────────────────
  Widget _buildAvailableTimes() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Card(
        elevation: 2,
        shadowColor: Colors.black.withOpacity(0.06),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        color: Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Text(
                'الأوقات المتاحة',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: WesalColors.primary,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 12),
              _timeSlot('الأحد', '10:00 ص - 12:00 م', true),
              _timeSlot('الإثنين', '2:00 م - 4:00 م', true),
              _timeSlot('الثلاثاء', '10:00 ص - 1:00 م', true),
              _timeSlot('الأربعاء', '4:00 م - 6:00 م', false),
              _timeSlot('الخميس', '9:00 ص - 11:00 ص', true),
            ],
          ),
        ),
      ),
    );
  }

  // ── Reviews Section ─────────────────────────────────────────────────
  Widget _buildReviews() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Card(
        elevation: 2,
        shadowColor: Colors.black.withOpacity(0.06),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        color: Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton(
                    onPressed: () {},
                    child: Text(
                      'عرض الكل',
                      style: TextStyle(color: WesalColors.accent, fontSize: 13),
                    ),
                  ),
                  const Text(
                    'التقييمات',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: WesalColors.primary,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _reviewItem(
                'أحمد محمد',
                5.0,
                'طبيب ممتاز، استمع إلي جيداً وقدم نصائح عملية مفيدة.',
                'منذ أسبوع',
              ),
              const SizedBox(height: 12),
              Divider(color: Colors.grey.shade100),
              const SizedBox(height: 12),
              _reviewItem(
                'سارة عبدالله',
                4.5,
                'جلسة مريحة ومفيدة. أنصح بالحجز مسبقاً.',
                'منذ شهر',
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Bottom Button ───────────────────────────────────────────────────
  Widget _buildBottomButton() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            onPressed: _navigateToBooking,
            style: ElevatedButton.styleFrom(
              backgroundColor: WesalColors.accent,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.calendar_today, size: 20),
                SizedBox(width: 8),
                Text(
                  'حجز موعد',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Helper Widgets ──────────────────────────────────────────────────
  Widget _infoRow(IconData icon, String title, String value) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                value,
                style: TextStyle(
                  color: WesalColors.primary.withOpacity(0.85),
                  fontSize: 13,
                ),
              ),
              Text(
                title,
                style: TextStyle(
                  color: Colors.grey.shade500,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Icon(icon, color: WesalColors.accent, size: 20),
      ],
    );
  }

  Widget _timeSlot(String day, String time, bool available) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          if (available)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: Colors.green.shade200),
              ),
              child: Text(
                'متاح',
                style: TextStyle(
                  color: Colors.green.shade700,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
            )
          else
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: Colors.red.shade200),
              ),
              child: Text(
                'محجوز',
                style: TextStyle(
                  color: Colors.red.shade700,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          const Spacer(),
          Text(
            time,
            style: TextStyle(
              color: available
                  ? WesalColors.primary.withOpacity(0.8)
                  : Colors.grey.shade400,
              fontSize: 13,
            ),
          ),
          const SizedBox(width: 12),
          Text(
            day,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: available ? WesalColors.primary : Colors.grey.shade400,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _reviewItem(String name, double rating, String review, String date) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: WesalColors.primary,
                      fontSize: 13,
                    ),
                  ),
                  Text(
                    date,
                    style: TextStyle(color: Colors.grey.shade400, fontSize: 11),
                  ),
                ],
              ),
            ),
            Row(
              children: List.generate(5, (index) {
                return Icon(
                  index < rating.round() ? Icons.star : Icons.star_border,
                  color: Colors.amber,
                  size: 14,
                );
              }),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          review,
          textDirection: TextDirection.rtl,
          style: TextStyle(
            color: WesalColors.primary.withOpacity(0.8),
            fontSize: 13,
            height: 1.6,
          ),
        ),
      ],
    );
  }
}

// ─── Stat Card ───────────────────────────────────────────────────────────────
class _StatCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String value;
  final String label;

  const _StatCard({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shadowColor: Colors.black.withOpacity(0.06),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: iconColor.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: iconColor, size: 22),
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: WesalColors.primary,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(color: Colors.grey.shade500, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }
}
