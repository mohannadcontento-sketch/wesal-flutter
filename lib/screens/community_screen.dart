import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../constants/app_colors.dart';
import '../models/post.dart';
import '../services/api_service.dart';
import 'post_detail_screen.dart';

class CommunityScreen extends StatefulWidget {
  const CommunityScreen({super.key});

  static const String routeName = '/community';

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  final List<String> _tabs = ['الكل', 'مشاركاتي', 'المحفوظات'];

  List<Post> _allPosts = [];
  List<Post> _myPosts = [];
  List<Post> _savedPosts = [];
  List<Post> _filteredPosts = [];
  bool _isLoading = true;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);
    _tabController.addListener(_onTabChanged);
    _searchController.addListener(_onSearchChanged);
    _loadData();
  }

  @override
  void dispose() {
    _tabController.removeListener(_onTabChanged);
    _tabController.dispose();
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onTabChanged() {
    if (_tabController.indexIsChanging) return;
    _applyFilters();
    setState(() {});
  }

  void _onSearchChanged() {
    _searchQuery = _searchController.text.trim();
    _applyFilters();
    setState(() {});
  }

  void _applyFilters() {
    List<Post> source;
    final tab = _tabController.index;
    if (tab == 0) {
      source = _allPosts;
    } else if (tab == 1) {
      source = _myPosts;
    } else {
      source = _savedPosts;
    }

    if (_searchQuery.isEmpty) {
      _filteredPosts = source;
    } else {
      _filteredPosts = source
          .where((p) =>
              p.content.contains(_searchQuery) ||
              p.authorName.contains(_searchQuery) ||
              p.moodTags.any((m) => m.contains(_searchQuery)))
          .toList();
    }
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    _error = '';
    try {
      final api = ApiService();
      _allPosts = await api.fetchPosts(section: 'shares');
      _myPosts = _allPosts.where((p) => p.authorName == 'سارة الحربي').toList();
      _savedPosts = _allPosts.where((p) => p.isBookmarked == true).toList();
      _filteredPosts = _allPosts;
    } catch (e) {
      _error = 'حدث خطأ أثناء تحميل البيانات';
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _onRefresh() async {
    await _loadData();
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: WesalColors.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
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
          'المجتمع',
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
          // Search bar
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'ابحث في المنشورات...',
                hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
                prefixIcon: const Icon(Icons.search, color: WesalColors.accent),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, color: Colors.grey, size: 20),
                        onPressed: () => _searchController.clear(),
                      )
                    : null,
                filled: true,
                fillColor: WesalColors.warm,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey.shade200),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: WesalColors.accent, width: 1.5),
                ),
              ),
            ),
          ),

          // Tabs
          Container(
            color: Colors.white,
            child: TabBar(
              controller: _tabController,
              labelColor: WesalColors.primary,
              unselectedLabelColor: Colors.grey.shade500,
              indicatorColor: WesalColors.accent,
              indicatorWeight: 3,
              indicatorSize: TabBarIndicatorSize.label,
              tabs: _tabs.map((tab) => Tab(text: tab)).toList(),
            ),
          ),

          // Content
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: WesalColors.accent))
                : _error.isNotEmpty
                    ? _buildErrorState()
                    : _buildPostsList(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.pushNamed(context, '/create-post');
          if (result == true) {
            _onRefresh();
          }
        },
        backgroundColor: WesalColors.accent,
        child: const Icon(Icons.add, color: Colors.white, size: 28),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(16)),
        ),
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
            onPressed: _onRefresh,
            style: ElevatedButton.styleFrom(backgroundColor: WesalColors.accent),
            child: const Text('إعادة المحاولة', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _buildPostsList() {
    if (_filteredPosts.isEmpty) {
      final tab = _tabController.index;
      String emptyMessage;
      IconData emptyIcon;

      if (_searchQuery.isNotEmpty) {
        emptyMessage = 'لا توجد نتائج مطابقة لـ "$_searchQuery"';
        emptyIcon = Icons.search_off;
      } else if (tab == 0) {
        emptyMessage = 'لا توجد منشورات بعد';
        emptyIcon = Icons.article_outlined;
      } else if (tab == 1) {
        emptyMessage = 'لا توجد مشاركات لك بعد';
        emptyIcon = Icons.edit_note_outlined;
      } else {
        emptyMessage = 'لا توجد محفوظات بعد';
        emptyIcon = Icons.bookmark_border;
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
          ],
        ),
      );
    }

    return RefreshIndicator(
      color: WesalColors.accent,
      onRefresh: _onRefresh,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        itemCount: _filteredPosts.length,
        itemBuilder: (context, index) {
          return _CommunityPostCard(
            post: _filteredPosts[index],
            onTap: () => Navigator.pushNamed(
              context,
              PostDetailScreen.routeName,
              arguments: _filteredPosts[index].id,
            ),
            onComment: () {
              Navigator.pushNamed(
                context,
                PostDetailScreen.routeName,
                arguments: _filteredPosts[index].id,
              );
            },
            onBookmark: () async {
              await ApiService().toggleBookmark(_filteredPosts[index].id);
              _showSnackBar('تم تحديث المحفوظات');
              _onRefresh();
            },
          );
        },
      ),
    );
  }
}

// ─── Community Post Card ─────────────────────────────────────────────────────
class _CommunityPostCard extends StatefulWidget {
  final Post post;
  final VoidCallback onTap;
  final VoidCallback onComment;
  final VoidCallback onBookmark;

  const _CommunityPostCard({
    required this.post,
    required this.onTap,
    required this.onComment,
    required this.onBookmark,
  });

  @override
  State<_CommunityPostCard> createState() => _CommunityPostCardState();
}

class _CommunityPostCardState extends State<_CommunityPostCard> {
  late bool _isLiked;
  late int _likes;
  late bool _isBookmarked;

  @override
  void initState() {
    super.initState();
    _isLiked = false;
    _likes = widget.post.likes;
    _isBookmarked = widget.post.isBookmarked == true;
  }

  String _formatTime(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);
    if (diff.inMinutes < 1) return 'الآن';
    if (diff.inMinutes < 60) return 'منذ ${diff.inMinutes} دقيقة';
    if (diff.inHours < 24) return 'منذ ${diff.inHours} ساعة';
    if (diff.inDays < 7) return 'منذ ${diff.inDays} يوم';
    return DateFormat('dd/MM/yyyy').format(date);
  }

  Future<void> _toggleLike() async {
    setState(() {
      _isLiked = !_isLiked;
      _likes += _isLiked ? 1 : -1;
    });
    await ApiService().toggleLike(widget.post.id);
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
        return WesalColors.accentLight;
    }
  }

  @override
  Widget build(BuildContext context) {
    final post = widget.post;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GestureDetector(
        onTap: widget.onTap,
        child: Card(
          elevation: 2,
          shadowColor: Colors.black.withOpacity(0.08),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          color: Colors.white,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                // Author
                Row(
                  children: [
                    CircleAvatar(
                      radius: 22,
                      backgroundColor: post.isAnon
                          ? Colors.grey.shade200
                          : WesalColors.accentLight,
                      child: Icon(
                        post.isAnon ? Icons.person_off : Icons.person,
                        color: post.isAnon ? Colors.grey : WesalColors.primary,
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Text(
                                post.isAnon ? 'مجهول' : post.authorName,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: WesalColors.primary,
                                  fontSize: 14,
                                ),
                              ),
                              if ((post.authorBadge ?? '').isNotEmpty && !post.isAnon) ...[
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: WesalColors.accentLight,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    post.authorBadge ?? '',
                                    style: const TextStyle(
                                      color: WesalColors.accentDark,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _formatTime(post.createdAt ?? DateTime.now()),
                            style: TextStyle(color: Colors.grey.shade500, fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Content
                Text(
                  post.content,
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.7,
                    color: WesalColors.primary,
                  ),
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 10),

                // Mood tags
                if (post.moodTags.isNotEmpty)
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: post.moodTags.map((mood) {
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: _getMoodColor(mood),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          mood,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: _getMoodColor(mood).computeLuminance() > 0.5
                                ? WesalColors.primary
                                : Colors.white,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                const SizedBox(height: 14),

                Divider(color: Colors.grey.shade100, thickness: 1),

                // Actions
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _CommunityActionButton(
                      icon: Icons.favorite,
                      label: _likes.toString(),
                      isActive: _isLiked,
                      activeColor: Colors.red.shade400,
                      onTap: _toggleLike,
                    ),
                    _CommunityActionButton(
                      icon: Icons.chat_bubble_outline,
                      label: '${post.comments}',
                      isActive: false,
                      activeColor: WesalColors.accent,
                      onTap: widget.onComment,
                    ),
                    _CommunityActionButton(
                      icon: _isBookmarked
                          ? Icons.bookmark
                          : Icons.bookmark_border,
                      label: '',
                      isActive: _isBookmarked,
                      activeColor: WesalColors.accentDark,
                      onTap: () {
                        setState(() => _isBookmarked = !_isBookmarked);
                        widget.onBookmark();
                      },
                    ),
                    _CommunityActionButton(
                      icon: Icons.share_outlined,
                      label: '',
                      isActive: false,
                      activeColor: WesalColors.secondary,
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('تم نسخ رابط المنشور')),
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Community Action Button ─────────────────────────────────────────────────
class _CommunityActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final Color activeColor;
  final VoidCallback onTap;

  const _CommunityActionButton({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.activeColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 20, color: isActive ? activeColor : Colors.grey.shade400),
            if (label.isNotEmpty) ...[
              const SizedBox(width: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: isActive ? activeColor : Colors.grey.shade500,
                  fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
