import 'dart:async';
import 'package:flutter/material.dart';

// ─── Brand Colors ────────────────────────────────────────────────────────────
class WesalColors {
  static const Color primary = Color(0xFF172a39);
  static const Color accent = Color(0xFF73b3ce);
  static const Color accentLight = Color(0xFFd6f3f4);
  static const Color warm = Color(0xFFf8f5f0);
  static const Color secondary = Color(0xFF004346);
  static const Color accentDark = Color(0xFF508992);
}

// ─── Data Models ─────────────────────────────────────────────────────────────
class ChatConversation {
  final String id;
  final String doctorName;
  final String lastMessage;
  final DateTime lastMessageAt;
  final int unreadCount;
  final String? doctorAvatar;

  const ChatConversation({
    required this.id,
    required this.doctorName,
    required this.lastMessage,
    required this.lastMessageAt,
    this.unreadCount = 0,
    this.doctorAvatar,
  });
}

// ─── Mock Api Service Stub ──────────────────────────────────────────────────
class _ChatApiService {
  static final _ChatApiService _instance = _ChatApiService._internal();
  factory _ChatApiService() => _instance;
  _ChatApiService._internal();

  Future<List<ChatConversation>> fetchConversations() async {
    await Future.delayed(const Duration(milliseconds: 700));
    return _mockConversations;
  }
}

final List<ChatConversation> _mockConversations = [
  ChatConversation(
    id: 'c1',
    doctorName: 'د. فاطمة الزهراء',
    lastMessage: 'كيف حالك اليوم؟ أتمنى أن تكوني بخير.',
    lastMessageAt: DateTime.now().subtract(const Duration(minutes: 5)),
    unreadCount: 2,
  ),
  ChatConversation(
    id: 'c2',
    doctorName: 'د. محمد القحطاني',
    lastMessage: 'تم تأكيد موعدك ليوم الأحد القادم',
    lastMessageAt: DateTime.now().subtract(const Duration(hours: 2)),
    unreadCount: 0,
  ),
  ChatConversation(
    id: 'c3',
    doctorName: 'د. ليلى السالم',
    lastMessage: 'شكراً لك على مشاركة أفكارك في الجلسة الأخيرة.',
    lastMessageAt: DateTime.now().subtract(const Duration(days: 1)),
    unreadCount: 1,
  ),
  ChatConversation(
    id: 'c4',
    doctorName: 'د. عبدالله الحربي',
    lastMessage: 'هل يمكنك تذكّر التمارين التي ناقشناها؟',
    lastMessageAt: DateTime.now().subtract(const Duration(days: 3)),
    unreadCount: 0,
  ),
];

// ─── Chat List Screen ───────────────────────────────────────────────────────
class ChatListScreen extends StatefulWidget {
  const ChatListScreen({super.key});

  static const String routeName = '/chat-list';

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  List<ChatConversation> _conversations = [];
  bool _isLoading = true;
  bool _isRefreshing = false;
  String _error = '';
  Timer? _pollingTimer;

  @override
  void initState() {
    super.initState();
    _loadData();
    _pollingTimer = Timer.periodic(const Duration(seconds: 15), (_) {
      _pollConversations();
    });
  }

  @override
  void dispose() {
    _pollingTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    _error = '';
    try {
      final api = _ChatApiService();
      _conversations = await api.fetchConversations();
    } catch (e) {
      _error = 'حدث خطأ أثناء تحميل المحادثات';
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _pollConversations() async {
    try {
      final api = _ChatApiService();
      final updated = await api.fetchConversations();
      if (mounted) {
        setState(() => _conversations = updated);
      }
    } catch (_) {
      // silent for polling
    }
  }

  Future<void> _onRefresh() async {
    setState(() => _isRefreshing = true);
    try {
      final api = _ChatApiService();
      _conversations = await api.fetchConversations();
    } catch (e) {
      _error = 'حدث خطأ أثناء تحميل المحادثات';
    } finally {
      setState(() => _isRefreshing = false);
    }
  }

  String _formatTimestamp(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);
    if (diff.inMinutes < 1) return 'الآن';
    if (diff.inMinutes < 60) return '${diff.inMinutes} د';
    if (diff.inHours < 24) return '${diff.inHours} س';
    if (diff.inDays == 1) return 'أمس';
    if (diff.inDays < 7) return '${diff.inDays} أيام';
    return '${date.day}/${date.month}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: WesalColors.warm,
      appBar: AppBar(
        backgroundColor: WesalColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'المحادثات',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: WesalColors.accent),
      );
    }

    if (_error.isNotEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            Text(_error, style: TextStyle(color: Colors.grey.shade500, fontSize: 15)),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _onRefresh,
              style: ElevatedButton.styleFrom(backgroundColor: WesalColors.accent),
              child: const Text('إعادة المحاولة', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      );
    }

    if (_conversations.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.chat_bubble_outline, size: 80, color: WesalColors.accent.withOpacity(0.4)),
            const SizedBox(height: 16),
            const Text(
              'لا توجد محادثات',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: WesalColors.primary),
            ),
            const SizedBox(height: 8),
            Text(
              'ستظهر محادثاتك مع الأطباء هنا',
              style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      color: WesalColors.accent,
      onRefresh: _onRefresh,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: _conversations.length,
        separatorBuilder: (_, __) => Divider(
          height: 1,
          indent: 72,
          color: Colors.grey.shade200,
        ),
        itemBuilder: (context, index) {
          final convo = _conversations[index];
          return _ConversationTile(
            conversation: convo,
            formattedTime: _formatTimestamp(convo.lastMessageAt),
            onTap: () {
              Navigator.pushNamed(
                context,
                '/chat',
                arguments: {
                  'conversationId': convo.id,
                  'doctorName': convo.doctorName,
                },
              );
            },
          );
        },
      ),
    );
  }
}

// ─── Conversation Tile ──────────────────────────────────────────────────────
class _ConversationTile extends StatelessWidget {
  final ChatConversation conversation;
  final String formattedTime;
  final VoidCallback onTap;

  const _ConversationTile({
    required this.conversation,
    required this.formattedTime,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // Use last letter of Arabic name for the avatar initial
    final name = conversation.doctorName;
    final initial = name.isNotEmpty ? name[name.length - 1] : '?';
    final hasUnread = conversation.unreadCount > 0;

    return InkWell(
      onTap: onTap,
      splashColor: WesalColors.accentLight.withOpacity(0.5),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            // Avatar
            Container(
              width: 52,
              height: 52,
              decoration: const BoxDecoration(
                color: WesalColors.accent,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Text(
                initial,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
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
                          name,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: hasUnread ? FontWeight.bold : FontWeight.w600,
                            color: WesalColors.primary,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        formattedTime,
                        style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          conversation.lastMessage,
                          style: TextStyle(
                            fontSize: 13,
                            color: hasUnread ? WesalColors.primary : Colors.grey.shade500,
                            fontWeight: hasUnread ? FontWeight.w500 : FontWeight.normal,
                          ),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      ),
                      if (hasUnread) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: const BoxDecoration(
                            color: WesalColors.accent,
                            shape: BoxShape.circle,
                          ),
                          constraints: const BoxConstraints(minWidth: 22),
                          child: Text(
                            conversation.unreadCount > 99
                                ? '99+'
                                : '${conversation.unreadCount}',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
