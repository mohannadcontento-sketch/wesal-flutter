import 'dart:async';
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
class ChatMessageData {
  final String id;
  final String content;
  final String senderId;
  final String senderName;
  final DateTime createdAt;
  final bool isMine;
  final bool isRead;

  const ChatMessageData({
    required this.id,
    required this.content,
    required this.senderId,
    required this.senderName,
    required this.createdAt,
    required this.isMine,
    this.isRead = false,
  });
}

// ─── Mock Api Service Stub ──────────────────────────────────────────────────
class _ChatDetailApiService {
  static final _ChatDetailApiService _instance = _ChatDetailApiService._internal();
  factory _ChatDetailApiService() => _instance;
  _ChatDetailApiService._internal();

  final List<ChatMessageData> _mockMessages = [
    ChatMessageData(
      id: 'm1',
      content: 'مرحباً! كيف حالك اليوم؟',
      senderId: 'doctor1',
      senderName: 'د. فاطمة',
      createdAt: DateTime.now().subtract(const Duration(hours: 1, minutes: 10)),
      isMine: false,
      isRead: true,
    ),
    ChatMessageData(
      id: 'm2',
      content: 'أهلاً دكتورة، الحمد لله بخير',
      senderId: 'me',
      senderName: 'أنا',
      createdAt: DateTime.now().subtract(const Duration(hours: 1, minutes: 8)),
      isMine: true,
      isRead: true,
    ),
    ChatMessageData(
      id: 'm3',
      content: 'أريد أن أسألك عن بعض التمارين التي يمكنني ممارستها للتعامل مع القلق.',
      senderId: 'me',
      senderName: 'أنا',
      createdAt: DateTime.now().subtract(const Duration(hours: 1, minutes: 7)),
      isMine: true,
      isRead: true,
    ),
    ChatMessageData(
      id: 'm4',
      content: 'بالتأكيد! هناك تمارين التنفس العميق التي تكون فعّالة جداً. خذ نفساً عميقاً من الأنف لمدة 4 ثوانٍ، احبسه لمدة 7 ثوانٍ، ثم أخرجه من الفم لمدة 8 ثوانٍ.',
      senderId: 'doctor1',
      senderName: 'د. فاطمة',
      createdAt: DateTime.now().subtract(const Duration(hours: 1, minutes: 5)),
      isMine: false,
      isRead: true,
    ),
    ChatMessageData(
      id: 'm5',
      content: 'كما أنصحك بتمرين الاسترخاء التدريجي للعضلات. ابدأ بتحريك أصابع قدميك ثم ارتفع تدريجياً حتى الرأس.',
      senderId: 'doctor1',
      senderName: 'د. فاطمة',
      createdAt: DateTime.now().subtract(const Duration(hours: 1, minutes: 4)),
      isMine: false,
      isRead: true,
    ),
    ChatMessageData(
      id: 'm6',
      content: 'شكراً دكتورة، سأجربها إن شاء الله',
      senderId: 'me',
      senderName: 'أنا',
      createdAt: DateTime.now().subtract(const Duration(hours: 1)),
      isMine: true,
      isRead: true,
    ),
    ChatMessageData(
      id: 'm7',
      content: 'كيف حالك اليوم؟ أتمنى أن تكوني بخير.',
      senderId: 'doctor1',
      senderName: 'د. فاطمة',
      createdAt: DateTime.now().subtract(const Duration(minutes: 5)),
      isMine: false,
      isRead: false,
    ),
  ];

  Future<List<ChatMessageData>> fetchMessages() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return List.from(_mockMessages);
  }

  Future<bool> sendMessage(String content) async {
    await Future.delayed(const Duration(milliseconds: 400));
    _mockMessages.add(ChatMessageData(
      id: 'm${DateTime.now().millisecondsSinceEpoch}',
      content: content,
      senderId: 'me',
      senderName: 'أنا',
      createdAt: DateTime.now(),
      isMine: true,
      isRead: false,
    ));
    return true;
  }

  // Simulate doctor reply
  Future<void> _simulateDoctorReply() async {
    await Future.delayed(const Duration(seconds: 2));
    _mockMessages.add(ChatMessageData(
      id: 'm${DateTime.now().millisecondsSinceEpoch + 1}',
      content: 'شكراً لرسالتك. هل تريد مناقشة هذا الموضوع بتفصيل أكثر في الجلسة القادمة؟',
      senderId: 'doctor1',
      senderName: 'د. فاطمة',
      createdAt: DateTime.now(),
      isMine: false,
      isRead: false,
    ));
  }

  Future<void> sendAndAwaitReply(String content) async {
    await sendMessage(content);
    _simulateDoctorReply();
  }
}

// ─── Chat Screen ────────────────────────────────────────────────────────────
class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  static const String routeName = '/chat';

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _focusNode = FocusNode();

  List<ChatMessageData> _messages = [];
  bool _isLoading = true;
  bool _isSending = false;
  String _error = '';
  String _doctorName = 'الدكتور';
  String _conversationId = '';
  Timer? _pollingTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final args =
          ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      if (args != null) {
        _conversationId = args['conversationId'] ?? '';
        _doctorName = args['doctorName'] ?? 'الدكتور';
        setState(() {});
      }
      _loadMessages();
      _startPolling();
    });
  }

  @override
  void dispose() {
    _pollingTimer?.cancel();
    _messageController.dispose();
    _scrollController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _startPolling() {
    _pollingTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      _pollMessages();
    });
  }

  Future<void> _loadMessages() async {
    setState(() {
      _isLoading = true;
      _error = '';
    });
    try {
      final api = _ChatDetailApiService();
      final msgs = await api.fetchMessages();
      if (!mounted) return;
      setState(() {
        _messages = msgs;
        _isLoading = false;
      });
      _scrollToBottom();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _error = 'حدث خطأ أثناء تحميل الرسائل';
      });
    }
  }

  Future<void> _pollMessages() async {
    if (_conversationId.isEmpty) return;
    try {
      final api = _ChatDetailApiService();
      final msgs = await api.fetchMessages();
      if (!mounted) return;
      final hasNew = msgs.length != _messages.length;
      if (hasNew) {
        setState(() => _messages = msgs);
        _scrollToBottom();
      }
    } catch (_) {
      // silent for polling
    }
  }

  Future<void> _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty || _isSending) return;

    _messageController.clear();
    _focusNode.unfocus();

    // Optimistic message
    final optimisticMsg = ChatMessageData(
      id: 'temp_${DateTime.now().millisecondsSinceEpoch}',
      content: text,
      senderId: 'me',
      senderName: 'أنا',
      createdAt: DateTime.now(),
      isMine: true,
      isRead: false,
    );

    setState(() {
      _messages.add(optimisticMsg);
      _isSending = true;
    });
    _scrollToBottom();

    try {
      final api = _ChatDetailApiService();
      await api.sendAndAwaitReply(text);
      // Next poll will pick up the doctor's reply
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('فشل إرسال الرسالة'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSending = false);
      }
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  String _formatMessageTime(DateTime date) {
    final hour = date.hour;
    final minute = date.minute.toString().padLeft(2, '0');
    if (hour == 0) return '12:$minute ص';
    if (hour < 12) return '$hour:$minute ص';
    if (hour == 12) return '12:$minute م';
    return '${hour - 12}:$minute م';
  }

  String _formatMessageDate(DateTime date) {
    final now = DateTime.now();
    if (date.year == now.year && date.month == now.month && date.day == now.day) {
      return 'اليوم';
    }
    if (date.year == now.year &&
        date.month == now.month &&
        date.day == now.day - 1) {
      return 'أمس';
    }
    return '${date.day}/${date.month}/${date.year}';
  }

  bool _shouldShowDateSeparator(int index) {
    if (index == 0) return true;
    final current = _messages[index].createdAt;
    final previous = _messages[index - 1].createdAt;
    return current.year != previous.year ||
        current.month != previous.month ||
        current.day != previous.day;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _WesalColors.warm,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          Expanded(child: _buildMessageList()),
          _buildInputArea(),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    final name = _doctorName;
    final initial = name.isNotEmpty ? name[name.length - 1] : '?';

    return AppBar(
      backgroundColor: _WesalColors.primary,
      foregroundColor: Colors.white,
      elevation: 0,
      centerTitle: true,
      leading: IconButton(
        icon: const Icon(Icons.arrow_forward),
        onPressed: () => Navigator.of(context).pop(),
      ),
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: const BoxDecoration(
              color: _WesalColors.accent,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              initial,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const Text(
                'متصل',
                style: TextStyle(fontSize: 11, color: _WesalColors.accentLight),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMessageList() {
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
            Icon(Icons.error_outline, size: 48, color: Colors.grey.shade400),
            const SizedBox(height: 12),
            Text(_error, style: TextStyle(color: Colors.grey.shade500)),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _loadMessages,
              style: ElevatedButton.styleFrom(backgroundColor: _WesalColors.accent),
              child: const Text('إعادة المحاولة', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      );
    }

    if (_messages.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.chat_outlined,
                size: 64, color: _WesalColors.accent.withOpacity(0.4)),
            const SizedBox(height: 16),
            const Text(
              'ابدأ المحادثة الآن',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: _messages.length,
      itemBuilder: (context, index) {
        if (_shouldShowDateSeparator(index)) {
          return Column(
            children: [
              _DateSeparator(date: _formatMessageDate(_messages[index].createdAt)),
              _MessageBubble(message: _messages[index]),
            ],
          );
        }
        return _MessageBubble(message: _messages[index]);
      },
    );
  }

  Widget _buildInputArea() {
    return Container(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 12,
        bottom: MediaQuery.of(context).padding.bottom + 12,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Attachment
          Container(
            decoration: BoxDecoration(
              color: _WesalColors.accentLight,
              shape: BoxShape.circle,
            ),
            child: IconButton(
              icon: Icon(Icons.attach_file, color: _WesalColors.accentDark, size: 22),
              onPressed: () {},
              constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
            ),
          ),
          const SizedBox(width: 8),
          // Text field
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: _WesalColors.warm,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: TextField(
                controller: _messageController,
                focusNode: _focusNode,
                textAlign: TextAlign.right,
                maxLines: 4,
                minLines: 1,
                decoration: InputDecoration(
                  hintText: 'اكتب رسالة...',
                  hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                ),
                onSubmitted: (_) => _sendMessage(),
              ),
            ),
          ),
          const SizedBox(width: 8),
          // Send
          Container(
            decoration: const BoxDecoration(
              color: _WesalColors.primary,
              shape: BoxShape.circle,
            ),
            child: IconButton(
              icon: _isSending
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Icon(Icons.send_rounded, color: Colors.white),
              onPressed: _isSending ? null : _sendMessage,
              constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Date Separator ─────────────────────────────────────────────────────────
class _DateSeparator extends StatelessWidget {
  final String date;
  const _DateSeparator({required this.date});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          decoration: BoxDecoration(
            color: _WesalColors.accentLight.withOpacity(0.7),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            date,
            style: const TextStyle(
              fontSize: 12,
              color: _WesalColors.accentDark,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Message Bubble ─────────────────────────────────────────────────────────
class _MessageBubble extends StatelessWidget {
  final ChatMessageData message;
  const _MessageBubble({required this.message});

  @override
  Widget build(BuildContext context) {
    final isMine = message.isMine;
    final time = _formatTime(message.createdAt);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: isMine ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Flexible(
            child: Container(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.75,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: isMine ? _WesalColors.primary : _WesalColors.accentLight,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(18),
                  topRight: const Radius.circular(18),
                  bottomLeft:
                      isMine ? const Radius.circular(18) : const Radius.circular(4),
                  bottomRight:
                      isMine ? const Radius.circular(4) : const Radius.circular(18),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  // Sender name for other's messages
                  if (!isMine) ...[
                    Text(
                      message.senderName,
                      style: const TextStyle(
                        fontSize: 11,
                        color: _WesalColors.accentDark,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                  ],
                  // Content
                  Text(
                    message.content,
                    style: TextStyle(
                      fontSize: 14,
                      color: isMine ? Colors.white : _WesalColors.primary,
                      height: 1.4,
                    ),
                    textAlign: TextAlign.right,
                  ),
                  const SizedBox(height: 4),
                  // Time & read status
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        time,
                        style: TextStyle(
                          fontSize: 10,
                          color: isMine
                              ? Colors.white.withOpacity(0.7)
                              : Colors.grey.shade500,
                        ),
                      ),
                      if (isMine) ...[
                        const SizedBox(width: 4),
                        Icon(
                          message.isRead
                              ? Icons.done_all_rounded
                              : Icons.check_rounded,
                          size: 14,
                          color: message.isRead
                              ? _WesalColors.accent
                              : Colors.white.withOpacity(0.7),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Helpers ────────────────────────────────────────────────────────────────
String _formatTime(DateTime date) {
  final hour = date.hour;
  final minute = date.minute.toString().padLeft(2, '0');
  if (hour == 0) return '12:$minute ص';
  if (hour < 12) return '$hour:$minute ص';
  if (hour == 12) return '12:$minute م';
  return '${hour - 12}:$minute م';
}
