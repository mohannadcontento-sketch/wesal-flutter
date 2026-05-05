import 'package:flutter/material.dart';
import '../config/theme.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notificationsEnabled = true;
  bool _darkMode = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: WesalTheme.background,
      appBar: AppBar(
        title: const Text('الإعدادات'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // قسم الحساب
          _buildSectionTitle('الحساب'),
          _buildSettingItem(
            icon: Icons.person_outline,
            title: 'تعديل الملف الشخصي',
            onTap: () {},
          ),
          _buildSettingItem(
            icon: Icons.lock_outline,
            title: 'تغيير كلمة المرور',
            onTap: () {},
          ),
          _buildSettingItem(
            icon: Icons.email_outlined,
            title: 'تغيير البريد الإلكتروني',
            onTap: () {},
          ),

          const SizedBox(height: 24),

          // قسم الإشعارات
          _buildSectionTitle('الإشعارات'),
          SwitchListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 4),
            secondary: const Icon(Icons.notifications_outlined, color: WesalTheme.accent),
            title: const Text('الإشعارات'),
            subtitle: const Text('تلقي إشعارات حول النشاط', style: TextStyle(fontSize: 13, color: WesalTheme.darkGray)),
            value: _notificationsEnabled,
            onChanged: (value) => setState(() => _notificationsEnabled = value),
            activeThumbColor: WesalTheme.accent,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),

          const SizedBox(height: 24),

          // قسم المظهر
          _buildSectionTitle('المظهر'),
          SwitchListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 4),
            secondary: const Icon(Icons.dark_mode_outlined, color: WesalTheme.accent),
            title: const Text('الوضع الداكن'),
            subtitle: const Text('تفعيل المظهر الداكن', style: TextStyle(fontSize: 13, color: WesalTheme.darkGray)),
            value: _darkMode,
            onChanged: (value) => setState(() => _darkMode = value),
            activeThumbColor: WesalTheme.accent,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),

          const SizedBox(height: 24),

          // قسم التطبيق
          _buildSectionTitle('التطبيق'),
          _buildSettingItem(
            icon: Icons.language,
            title: 'اللغة',
            trailing: const Text('العربية', style: TextStyle(color: WesalTheme.darkGray)),
            onTap: () {},
          ),
          _buildSettingItem(
            icon: Icons.info_outline,
            title: 'حول التطبيق',
            trailing: const Text('الإصدار 1.0.0', style: TextStyle(color: WesalTheme.darkGray)),
            onTap: () {},
          ),
          _buildSettingItem(
            icon: Icons.privacy_tip_outlined,
            title: 'سياسة الخصوصية',
            onTap: () {},
          ),
          _buildSettingItem(
            icon: Icons.description_outlined,
            title: 'شروط الاستخدام',
            onTap: () {},
          ),

          const SizedBox(height: 24),

          // خطر
          _buildSectionTitle('منطقة الخطر'),
          Card(
            margin: const EdgeInsets.only(bottom: 16),
            color: WesalTheme.error.withOpacity(0.05),
            child: ListTile(
              leading: const Icon(Icons.delete_outline, color: WesalTheme.error),
              title: const Text(
                'حذف الحساب',
                style: TextStyle(color: WesalTheme.error, fontWeight: FontWeight.w600),
              ),
              subtitle: const Text(
                'سيتم حذف حسابك نهائياً',
                style: TextStyle(fontSize: 13, color: WesalTheme.gray),
              ),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              onTap: () => _showDeleteAccountDialog(),
            ),
          ),

          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: WesalTheme.accentDark,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildSettingItem({
    required IconData icon,
    required String title,
    Widget? trailing,
    required VoidCallback onTap,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(icon, color: WesalTheme.accent),
        title: Text(title),
        trailing: trailing ?? const Icon(Icons.chevron_left, color: WesalTheme.gray),
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  void _showDeleteAccountDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'حذف الحساب',
          style: TextStyle(color: WesalTheme.error),
        ),
        content: const Text(
          'هل أنت متأكد من حذف حسابك؟ لا يمكن التراجع عن هذا الإجراء.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.of(context).pushReplacementNamed('/login');
            },
            child: const Text(
              'حذف',
              style: TextStyle(color: WesalTheme.error, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
