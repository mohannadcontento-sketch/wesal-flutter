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
class BookmarkedPost {
  final String id;
  final String authorName;
  final String content;
  final int likesCount;
  final int commentsCount;
  final DateTime createdAt;
  final List<String> moodTags;

  const BookmarkedPost({
    required this.id,
    required this.authorName,
    required this.content,
    required this.likesCount,
    required this.commentsCount,
    required this.createdAt,
    required this.moodTags,
  });
}

// ─── Mock Api Service Stub ──────────────────────────────────────────────────
class _BookmarksApiService {
  static final _BookmarksApiService _instance =
      _BookmarksApiService._internal();
  factory _BookmarksApiService() => _instance;
  _BookmarksApiService._internal();

  final List<BookmarkedPost> _mockBookmarks = [
    BookmarkedPost(
      id: 'b1',
      authorName: 'د. أحمد المنصوري',
      content: 'التحدث عن مشاعرك ليس ضعفاً، بل هو أول خطوة نحو الشفاء. لا تخجل من طلب المساعدة.',
      likesCount: 24,
      commentsCount: 8,
      createdAt: DateTime.now().subtract(const Duration(hours: 5)),
      moodTags: ['متفائل', 'شاكر'],
    ),
    BookmarkedPost(
      id: 'b2',
      authorName: 'نورة الشمري',
      content: 'الحزن مشاعر طبيعية يجب أن نعبر عنها. لا تقمعوا مشاعركم، بل تعلموا كيف تتعاملون معها بطريقة صحية.',
      likesCount: 31,
      commentsCount: 12,
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
      moodTags: ['حزين', 'شاكر'],
    ),
    BookmarkedPost(
      id: 'b3',
      authorName: 'سارة الحربي',
      content: 'اليوم بدأت جلسة العلاج النفسي وأشعر بالراحة. أنصح الجميع بعدم التردد في استشارة متخصص.',
      likesCount: 18,
      commentsCount: 3,
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
      moodTags: ['سعيد', 'شاكر'],
    ),
    BookmarkedPost(
      id: 'b4',
      authorName: 'خالد العتيبي',
      content: 'الرياضة والمشي في الطبيعة ساعداني كثيراً في تحسين مزاجي. شاركوني تجاربكم!',
      likesCount: 9,
      commentsCount: 6,
      createdAt: DateTime.now().subtract(const Duration(days: 3)),
      moodTags: ['سعيد', 'متفائل'],
    ),
  ];

  Future<List<BookmarkedPost>> fetchBookmarks() async {
    await Future.delayed(const Duration(milliseconds: 600));
    return List.from(_mockBookmarks);
  }

  Future<bool> removeBookmark(String postId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    _mockBookmarks.removeWhere((b) => b.id == postId);
    return true;
  }
}

// ─── Bookmarks Screen ───────────────────────────────────────────────────────
class BookmarksScreen extends StatefulWidget {
  const BookmarksScreen({super.key});

  static const String routeName = '/bookmarks';

  @override
  State<BookmarksScreen> createState() => _BookmarksScreenState();
}

class _BookmarksScreenState extends State<BookmarksScreen> {
  List<BookmarkedPost> _bookmarks = [];
  bool _isLoading = true;
  bool _isRefreshing = false;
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
      final api = _BookmarksApiService();
      _bookmarks = await api.fetchBookmarks();
    } catch (e) {
      _error = 'حدث خطأ أثناء تحميل المحفوظات';
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _onRefresh() async {
    setState(() => _isRefreshing = true);
    try {
      final api = _BookmarksApiService();
      _bookmarks = await api.fetchBookmarks();
    } catch (e) {
      _error = 'حدث خطأ أثناء تحميل المحفوظات';
    } finally {
      setState(() => _isRefreshing = false);
    }
  }

  Future<void> _removeBookmark(String postId, int index) async {
    try {
      final api = _BookmarksApiService();
      await api.removeBookmark(postId);
      if (!mounted) return;
      setState(() {
        _bookmarks.removeAt(index);
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم إزالة المحفوظ'),
            backgroundColor: _WesalColors.accentDark,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('حدث خطأ أثناء إزالة المحفوظ'),
            backgroundColor: Colors.red,
          ),
        );
      }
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

  Color _getMoodColor(String mood) {
    switch (mood) {
      case 'سعيد':
        return Colors.amber.shade100;
      case 'حزين':
        return Colors.blue.shade100;
      case 'قلق':
        return Colors.orange.shade100;
      case 'متفائل':
        return Colors.green.shade100;
      case 'غاضب':
        return Colors.red.shade100;
      case 'شاكر':
        return Colors.teal.shade100;
      default:
        return _WesalColors.accentLight;
    }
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
          'المحفوظات',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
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

    if (_bookmarks.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.bookmark_border_rounded,
                size: 80, color: _WesalColors.accent.withOpacity(0.4)),
            const SizedBox(height: 16),
            const Text(
              'لا توجد محفوظات',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: _WesalColors.primary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'المشاركات التي تحفظها ستظهر هنا',
              style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      color: _WesalColors.accent,
      onRefresh: _onRefresh,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        itemCount: _bookmarks.length,
        itemBuilder: (context, index) {
          final post = _bookmarks[index];
          return Dismissible(
            key: ValueKey(post.id),
            direction: DismissDirection.startToEnd,
            confirmDismiss: (_) async {
              return await showDialog<bool>(
                context: context,
                barrierDismissible: true,
                builder: (ctx) => AlertDialog(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  title: const Text(
                    'إزالة المحفوظ',
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: _WesalColors.primary),
                  ),
                  content: const Text(
                    'هل تريد إزالة هذه المشاركة من المحفوظات؟',
                    style: TextStyle(color: Colors.grey),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(ctx).pop(false),
                      child: const Text('إلغاء',
                          style: TextStyle(color: Colors.grey)),
                    ),
                    TextButton(
                      onPressed: () => Navigator.of(ctx).pop(true),
                      child: const Text(
                        'إزالة',
                        style: TextStyle(
                            color: Colors.red, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              );
            },
            onDismissed: (_) => _removeBookmark(post.id, index),
            background: Container(
              alignment: Alignment.centerLeft,
              padding: const EdgeInsets.only(left: 24),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.delete_outline,
                      color: Colors.red.withOpacity(0.7)),
                  const SizedBox(height: 4),
                  Text(
                    'إزالة',
                    style: TextStyle(
                      color: Colors.red.withOpacity(0.7),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            child: _PostCard(
              post: post,
              formattedTime: _formatTimestamp(post.createdAt),
              getMoodColor: _getMoodColor,
            ),
          );
        },
      ),
    );
  }
}

// ─── Post Card (Bookmarked) ─────────────────────────────────────────────────
class _PostCard extends StatelessWidget {
  final BookmarkedPost post;
  final String formattedTime;
  final Color Function(String) getMoodColor;

  const _PostCard({
    required this.post,
    required this.formattedTime,
    required this.getMoodColor,
  });

  @override
  Widget build(BuildContext context) {
    final name = post.authorName;
    final initial = name.isNotEmpty ? name[name.length - 1] : '?';

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Author header ──
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: _WesalColors.accent.withOpacity(0.15),
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    initial,
                    style: const TextStyle(
                      color: _WesalColors.accent,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: _WesalColors.primary,
                        ),
                      ),
                      Text(
                        formattedTime,
                        style: TextStyle(
                            fontSize: 11, color: Colors.grey.shade500),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.bookmark,
                  color: _WesalColors.accent,
                  size: 22,
                ),
              ],
            ),
          ),

          // ── Content ──
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
            child: Text(
              post.content,
              style: const TextStyle(
                fontSize: 14,
                color: _WesalColors.primary,
                height: 1.6,
              ),
              textAlign: TextAlign.right,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
            ),
          ),

          // ── Mood tags ──
          if (post.moodTags.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Wrap(
                spacing: 6,
                runSpacing: 4,
                children: post.moodTags.map((mood) {
                  return Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: getMoodColor(mood).withOpacity(0.6),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      mood,
                      style: TextStyle(
                        fontSize: 11,
                        color: getMoodColor(mood).computeLuminance() > 0.5
                            ? _WesalColors.primary
                            : Colors.white,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),

          // ── Actions row ──
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 12),
            child: Row(
              children: [
                _ActionChip(
                  icon: Icons.favorite_border_rounded,
                  label: '${post.likesCount}',
                  onTap: () {},
                ),
                const SizedBox(width: 4),
                _ActionChip(
                  icon: Icons.chat_bubble_outline_rounded,
                  label: '${post.commentsCount}',
                  onTap: () {},
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ActionChip({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: Colors.grey.shade500),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                color: Colors.grey,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
