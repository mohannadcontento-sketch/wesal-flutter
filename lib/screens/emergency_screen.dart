import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../constants/app_colors.dart';
import 'home_screen.dart';

class EmergencyScreen extends StatefulWidget {
  const EmergencyScreen({super.key});

  static const String routeName = '/emergency';

  @override
  State<EmergencyScreen> createState() => _EmergencyScreenState();
}

class _EmergencyScreenState extends State<EmergencyScreen> {
  bool _showDangerSection = false;

  Future<void> _callNumber(String number) async {
    final uri = Uri.parse('tel:$number');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('لا يمكن إجراء المكالمة: $number'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: WesalColors.primary,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'الطوارئ',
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
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 12),

            // ── Emergency Header ────────────────────────────────────────
            _buildEmergencyHeader(),
            const SizedBox(height: 20),

            // ── SOS Information ─────────────────────────────────────────
            _buildSOSInfo(),
            const SizedBox(height: 20),

            // ── Emergency Phone Numbers ────────────────────────────────
            _buildEmergencyNumbers(),
            const SizedBox(height: 20),

            // ── Quick Call Buttons ─────────────────────────────────────
            _buildQuickCallButtons(),
            const SizedBox(height: 20),

            // ── Danger Section ─────────────────────────────────────────
            _buildDangerSection(),
            const SizedBox(height: 20),

            // ── Mental Health Hotline ───────────────────────────────────
            _buildMentalHealthHotline(),
            const SizedBox(height: 20),

            // ── Safety Tips ────────────────────────────────────────────
            _buildSafetyTips(),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  // ── Emergency Header ────────────────────────────────────────────────
  Widget _buildEmergencyHeader() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [
            Colors.red.shade700,
            Colors.red.shade500,
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.red.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.emergency,
                color: Colors.white,
                size: 40,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'في حالة الطوارئ',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 24,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'إذا كنت أو أي شخص تعرفه في خطر، اتصل فوراً بخدمات الطوارئ',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white.withOpacity(0.9),
                fontSize: 14,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 16),
            GestureDetector(
              onTap: () => _callNumber('911'),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 8,
                    ),
                  ],
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.phone, color: Colors.red, size: 22),
                    SizedBox(width: 8),
                    Text(
                      '911 - اتصل الآن',
                      style: TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                        letterSpacing: 2,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── SOS Information ─────────────────────────────────────────────────
  Widget _buildSOSInfo() {
    return Card(
      elevation: 2,
      shadowColor: Colors.black.withOpacity(0.06),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: WesalColors.warm,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Row(
              children: const [
                Text(
                  'معلومات SOS',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: WesalColors.primary,
                    fontSize: 17,
                  ),
                ),
                SizedBox(width: 8),
                Icon(Icons.info_outline, color: WesalColors.accent, size: 20),
              ],
            ),
            const SizedBox(height: 12),
            _sosInfoItem(
              Icons.local_hospital,
              'الإسعاف',
              '997',
              'خدمة الإسعاف الطارئة على مدار الساعة',
            ),
            const SizedBox(height: 8),
            _sosInfoItem(
              Icons.local_police,
              'الشرطة',
              '999',
              'خدمة الشرطة للطوارئ الأمنية',
            ),
            const SizedBox(height: 8),
            _sosInfoItem(
              Icons.health_and_safety,
              'الدفاع المدني',
              '998',
              'للحوادث والحرائق والإنقاذ',
            ),
          ],
        ),
      ),
    );
  }

  Widget _sosInfoItem(IconData icon, String title, String number, String desc) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  desc,
                  textDirection: TextDirection.rtl,
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 11),
                ),
                const SizedBox(height: 2),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: WesalColors.primary,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      number,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: WesalColors.accentDark,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: WesalColors.accentLight,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: WesalColors.accentDark, size: 22),
          ),
        ],
      ),
    );
  }

  // ── Emergency Phone Numbers ────────────────────────────────────────
  Widget _buildEmergencyNumbers() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        const Text(
          'أرقام الطوارئ',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: WesalColors.primary,
            fontSize: 17,
          ),
        ),
        const SizedBox(height: 12),
        _emergencyNumberCard(
          'مركز الأمومة والطفولة',
          '800-244-2222',
          Icons.child_care,
          Colors.pink.shade400,
        ),
        const SizedBox(height: 10),
        _emergencyNumberCard(
          'خط نجدة الأطفال',
          '116111',
          Icons.shield,
          Colors.orange.shade400,
        ),
        const SizedBox(height: 10),
        _emergencyNumberCard(
          'مكافحة العنف الأسري',
          '1919',
          Icons.family_restroom,
          Colors.purple.shade400,
        ),
      ],
    );
  }

  Widget _emergencyNumberCard(
    String title,
    String number,
    IconData icon,
    Color color,
  ) {
    return Card(
      elevation: 1,
      shadowColor: Colors.black.withOpacity(0.04),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      color: Colors.white,
      child: InkWell(
        onTap: () => _callNumber(number),
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: WesalColors.primary,
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      number,
                      style: TextStyle(
                        color: color,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                      textDirection: TextDirection.ltr,
                    ),
                  ],
                ),
              ),
              Icon(Icons.call, color: color, size: 24),
            ],
          ),
        ),
      ),
    );
  }

  // ── Quick Call Buttons ─────────────────────────────────────────────
  Widget _buildQuickCallButtons() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        const Text(
          'اتصل سريعاً',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: WesalColors.primary,
            fontSize: 17,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            _quickCallButton('الطوارئ', '911', Colors.red, Icons.emergency),
            const SizedBox(width: 10),
            _quickCallButton('الشرطة', '999', Colors.blue, Icons.local_police),
            const SizedBox(width: 10),
            _quickCallButton('الإسعاف', '997', Colors.green, Icons.local_hospital),
          ],
        ),
      ],
    );
  }

  Widget _quickCallButton(String label, String number, Color color, IconData icon) {
    return Expanded(
      child: GestureDetector(
        onTap: () => _callNumber(number),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: color.withOpacity(0.08),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: color.withOpacity(0.2)),
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: Colors.white, size: 22),
              ),
              const SizedBox(height: 8),
              Text(
                number,
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Danger Section ─────────────────────────────────────────────────
  Widget _buildDangerSection() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [
            Colors.red.shade50,
            Colors.red.shade100,
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.red.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Row(
              children: [
                Icon(Icons.warning_amber, color: Colors.red.shade600, size: 22),
                const SizedBox(width: 8),
                const Text(
                  'هل أنت في خطر؟',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.red,
                    fontSize: 17,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            const Text(
              'إذا كنت تشعر بأنك في خطر مباشر أو أن شخصاً ما يهدد سلامتك، اتصل فوراً بالرقم التالي:',
              textDirection: TextDirection.rtl,
              style: TextStyle(
                color: WesalColors.primary,
                fontSize: 13,
                height: 1.6,
              ),
            ),
            const SizedBox(height: 14),
            // Toggle danger section
            GestureDetector(
              onTap: () => setState(() => _showDangerSection = !_showDangerSection),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.red.shade600,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      _showDangerSection
                          ? Icons.expand_less
                          : Icons.expand_more,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 6),
                    const Text(
                      'عرض خطوات السلامة',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (_showDangerSection) ...[
              const SizedBox(height: 14),
              _dangerStep('1', 'ابقَ هادئاً وحاول التنفس بعمق'),
              const SizedBox(height: 6),
              _dangerStep('2', 'ابتعد عن مصدر الخطر فوراً'),
              const SizedBox(height: 6),
              _dangerStep('3', 'اتصل بالرقم 911 فوراً'),
              const SizedBox(height: 6),
              _dangerStep('4', 'أخبر شخصاً تثق به بموقعك'),
              const SizedBox(height: 6),
              _dangerStep('5', 'إذا كنت في المنزل، اقفل الباب واختبئ'),
              const SizedBox(height: 6),
              _dangerStep('6', 'لا تحاول المواجهة إذا لم تكن قادراً'),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: () => _callNumber('911'),
                  icon: const Icon(Icons.phone_in_talk, size: 20),
                  label: const Text(
                    'اتصل بالطوارئ الآن',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red.shade700,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _dangerStep(String number, String text) {
    return Row(
      children: [
        Expanded(
          child: Text(
            text,
            textDirection: TextDirection.rtl,
            style: TextStyle(
              color: WesalColors.primary.withOpacity(0.8),
              fontSize: 13,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Container(
          width: 26,
          height: 26,
          decoration: BoxDecoration(
            color: Colors.red.shade600,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              number,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ── Mental Health Hotline ───────────────────────────────────────────
  Widget _buildMentalHealthHotline() {
    return Card(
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
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text(
                        'خط الدعم النفسي',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: WesalColors.primary,
                          fontSize: 17,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'متاح على مدار الساعة - مجاني ومجهول',
                        style: TextStyle(
                          color: Colors.grey.shade500,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.teal.shade50,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.psychology, color: WesalColors.secondary, size: 26),
                ),
              ],
            ),
            const SizedBox(height: 14),
            GestureDetector(
              onTap: () => _callNumber('920005565'),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: WesalColors.accentLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.call, color: WesalColors.secondary, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      '920-005-565',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: WesalColors.secondary,
                        fontSize: 20,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'خط مساعدة الصحة النفسية - وزارة الصحة السعودية. متخصصون متاحون للاستماع ومساعدتك في أي وقت.',
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.right,
              style: TextStyle(
                color: WesalColors.primary.withOpacity(0.7),
                fontSize: 12,
                height: 1.6,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Safety Tips ────────────────────────────────────────────────────
  Widget _buildSafetyTips() {
    return Card(
      elevation: 2,
      shadowColor: Colors.black.withOpacity(0.06),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: WesalColors.warm,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            const Row(
              children: [
                Text(
                  'نصائح السلامة النفسية',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: WesalColors.primary,
                    fontSize: 17,
                  ),
                ),
                SizedBox(width: 8),
                Icon(Icons.lightbulb_outline, color: Colors.amber, size: 20),
              ],
            ),
            const SizedBox(height: 14),
            _safetyTip(Icons.self_improvement, 'مارس التأمل والتنفس العميق يومياً'),
            _safetyTip(Icons.group, 'تحدث مع شخص تثق به عن مشاعرك'),
            _safetyTip(Icons.directions_run, 'مارس الرياضة بانتظام'),
            _safetyTip(Icons.bedtime, 'حافظ على نظام نوم صحي'),
            _safetyTip(Icons.medication, 'التزم بالدواء إذا وصفه لك الطبيب'),
            _safetyTip(Icons.psychology, 'لا تتردد في طلب المساعدة المتخصصة'),
          ],
        ),
      ),
    );
  }

  Widget _safetyTip(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              text,
              textDirection: TextDirection.rtl,
              style: TextStyle(
                color: WesalColors.primary.withOpacity(0.8),
                fontSize: 13,
                height: 1.5,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Icon(icon, color: WesalColors.accent, size: 18),
        ],
      ),
    );
  }
}
