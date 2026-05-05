import 'package:flutter/material.dart';

// ─── Brand Colors ────────────────────────────────────────────────────────────
class _WesalColors {
  static const Color primary = Color(0xFF172a39);
  static const Color accent = Color(0xFF73b3ce);
  static const Color accentLight = Color(0xFFd6f3f4);
  static const Color warm = Color(0xFFf8f5f0);
  static const Color secondary = Color(0xFF004346);
  static const Color accentDark = Color(0xFF508992);
}

// ─── Data Models ─────────────────────────────────────────────────────────────
class NotificationData {
  final String id;
  final String type;
  final String title;
  final String body;
  final DateTime createdAt;
  bool isRead;

  NotificationData({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.createdAt,
    this.isRead = false,
  });

  NotificationData copyWith({bool? isRead}) {
    return NotificationData(
      id: id,
      type: type,
      title: title,
      body: body,
      createdAt: createdAt,
      isRead: isRead ?? this.isRead,
    );
  }
}

// ─── Mock Api Service Stub ──────────────────────────────────────────────────
class _NotificationsApiService {
  static final _NotificationsApiService _instance =
      _NotificationsApiService._internal();
  factory _NotificationsApiService() => _instance;
  _NotificationsApiService._internal();

  List<NotificationData> _mockNotifications = [
    NotificationData(
      id: 'n1',
      type: 'appointment',
      title: 'تذكير بموعد',
      body: 'لديك موعد مع د. فاطمة الزهراء غداً الساعة 10:00 صباحاً',
      createdAt: DateTime.now().subtract(const Duration(minutes: 15)),
      isRead: false,
    ),
    NotificationData(
      id: 'n2',
      type: 'chat',
      title: 'رسالة جديدة',
      body: 'أرسل لك د. محمد القحطاني رسالة جديدة',
      createdAt: DateTime.now().subtract(const Duration(hours: 1)),
      isRead: false,
    ),
    NotificationData(
      id: 'n3',
      type: 'community',
      title: 'تعليق جديد',
      body: 'علّق د. ليلى السالم على منشورك في المجتمع',
      createdAt: DateTime.now().subtract(const Duration(hours: 3)),
      isRead: false,
    ),
    NotificationData(
      id: 'n4',
      type: 'achievement',
      title: 'إنجاز جديد',
      body: 'تهانينا! حصلت على شارة "مشارك نشط" بفضل تفاعلك المستمر',
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
      isRead: true,
    ),
    NotificationData(
      id: 'n5',
      type: 'doctor',
      title: 'موعد مؤكد',
      body: 'تم تأكيد موعدك مع د. عبدالله الحربي ليوم الخميس',
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
      isRead: true,
    ),
    NotificationData(
      id: 'n6',
      type: 'system',
      title: 'تحديث النظام',
      body: 'تم إضافة ميزات جديدة لتحسين تجربتك في التطبيق',
      createdAt: DateTime.now().subtract(const Duration(days: 3)),
      isRead: true,
    ),
  ];

  Future<List<NotificationData>> fetchNotifications() async {
    await Future.delayed(const Duration(milliseconds: 600));
    return List.from(_mockNotifications);
  }

  Future<void> markAsRead(String id) async {
    await Future.delayed(const Duration(milliseconds: 200));
    final idx = _mockNotifications.indexWhere((n) => n.id == id);
    if (idx != -1) {
      _mockNotifications[idx] = _mockNotifications[idx].copyWith(isRead: true);
    }
  }

  Future<void> markAllAsRead() async {
    await Future.delayed(const Duration(milliseconds: 300));
    _mockNotifications =
        _mockNotifications.map((n) => n.copyWith(isRead: true)).toList();
  }
}

// ─── Notifications Screen ───────────────────────────────────────────────────
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  static const String routeName = '/notifications';

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  List<NotificationData> _notifications = [];
  bool _isLoading = true;
  bool _isRefreshing = false;
  bool _isMarkingAll = false;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _error = '';
    });
    try {
      final api = _NotificationsApiService();
      _notifications = await api.fetchNotifications();
    } catch (e) {
      _error = 'حدث خطأ أثناء تحميل الإشعارات';
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _onRefresh() async {
    setState(() => _isRefreshing = true);
    try {
      final api = _NotificationsApiService();
      _notifications = await api.fetchNotifications();
    } catch (e) {
      _error = 'حدث خطأ أثناء تحميل الإشعارات';
    } finally {
      setState(() => _isRefreshing = false);
    }
  }

  Future<void> _markAsRead(String id) async {
    final notif = _notifications.firstWhere((n) => n.id == id);
    if (notif.isRead) return;

    try {
      final api = _NotificationsApiService();
      await api.markAsRead(id);
      if (!mounted) return;
      setState(() {
        final index = _notifications.indexWhere((n) => n.id == id);
        if (index != -1) {
          _notifications[index] = _notifications[index].copyWith(isRead: true);
        }
      });
    } catch (_) {
      // silent
    }
  }

  Future<void> _markAllAsRead() async {
    setState(() => _isMarkingAll = true);
    try {
      final api = _NotificationsApiService();
      await api.markAllAsRead();
      if (!mounted) return;
      setState(() {
        _notifications = _notifications
            .map((n) => n.copyWith(isRead: true))
            .toList();
        _isMarkingAll = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم قراءة جميع الإشعارات'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        setState(() => _isMarkingAll = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('حدث خطأ أثناء تحديث الإشعارات'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  int get _unreadCount => _notifications.where((n) => !n.isRead).length;

  IconData _getIconForType(String type) {
    switch (type) {
      case 'appointment':
      case 'appointment_reminder':
        return Icons.calendar_today_rounded;
      case 'message':
      case 'chat':
        return Icons.chat_bubble_rounded;
      case 'doctor':
        return Icons.medical_services_rounded;
      case 'community':
      case 'post':
        return Icons.forum_rounded;
      case 'achievement':
      case 'badge':
        return Icons.emoji_events_rounded;
      case 'emergency':
        return Icons.warning_rounded;
      case 'system':
        return Icons.settings_rounded;
      default:
        return Icons.notifications_rounded;
    }
  }

  Color _getColorForType(String type) {
    switch (type) {
      case 'appointment':
      case 'appointment_reminder':
        return _WesalColors.accent;
      case 'message':
      case 'chat':
        return _WesalColors.accentDark;
      case 'doctor':
        return _WesalColors.secondary;
      case 'community':
      case 'post':
        return _WesalColors.accent;
      case 'achievement':
      case 'badge':
        return const Color(0xFFf59e0b);
      case 'emergency':
        return Colors.red;
      case 'system':
        return Colors.grey.shade500;
      default:
        return _WesalColors.accent;
    }
  }

  String _formatTimestamp(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);
    if (diff.inMinutes < 1) return 'الآن';
    if (diff.inMinutes < 60) return 'منذ ${diff.inMinutes} دقيقة';
    if (diff.inHours < 24) return 'منذ ${diff.inHours} ساعة';
    if (diff.inDays == 1) return 'أمس';
    if (diff.inDays < 7) return 'منذ ${diff.inDays} أيام';
    return '${date.day}/${date.month}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _WesalColors.warm,
      appBar: AppBar(
        backgroundColor: _WesalColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_forward),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'الإشعارات',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        actions: [
          if (_unreadCount > 0)
            TextButton(
              onPressed: _isMarkingAll ? null : _markAllAsRead,
              child: _isMarkingAll
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text(
                      'قراءة الكل',
                      style: TextStyle(
                          color: _WesalColors.accentLight, fontSize: 14),
                    ),
            ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: _WesalColors.accent),
      );
    }

    if (_error.isNotEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            Text(_error,
                style:
                    TextStyle(color: Colors.grey.shade500, fontSize: 15)),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _onRefresh,
              style: ElevatedButton.styleFrom(
                  backgroundColor: _WesalColors.accent),
              child: const Text('إعادة المحاولة',
                  style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      );
    }

    if (_notifications.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.notifications_off_outlined,
                size: 80, color: _WesalColors.accent.withOpacity(0.4)),
            const SizedBox(height: 16),
            const Text(
              'لا توجد إشعارات',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: _WesalColors.primary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'ستظهر إشعاراتك هنا',
              style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      color: _WesalColors.accent,
      onRefresh: _onRefresh,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: _notifications.length,
        separatorBuilder: (_, __) => Divider(
          height: 1,
          indent: 72,
          color: Colors.grey.shade200,
        ),
        itemBuilder: (context, index) {
          final notif = _notifications[index];
          final iconColor = _getColorForType(notif.type);
          final iconData = _getIconForType(notif.type);

          return InkWell(
            onTap: () => _markAsRead(notif.id),
            splashColor: _WesalColors.accentLight.withOpacity(0.5),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              color: notif.isRead
                  ? Colors.white
                  : _WesalColors.accentLight.withOpacity(0.3),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Icon
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: iconColor.withOpacity(0.12),
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Icon(iconData, color: iconColor, size: 22),
                  ),
                  const SizedBox(width: 14),
                  // Content
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                notif.title,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: notif.isRead
                                      ? FontWeight.w500
                                      : FontWeight.bold,
                                  color: _WesalColors.primary,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (!notif.isRead)
                              Container(
                                width: 8,
                                height: 8,
                                margin: const EdgeInsets.only(right: 8),
                                decoration: const BoxDecoration(
                                  color: _WesalColors.accent,
                                  shape: BoxShape.circle,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          notif.body,
                          style: TextStyle(
                            fontSize: 13,
                            color: notif.isRead
                                ? Colors.grey.shade500
                                : _WesalColors.primary,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _formatTimestamp(notif.createdAt),
                          style: TextStyle(
                              fontSize: 11, color: Colors.grey.shade400),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
