import 'package:flutter/material.dart';
import '../config/theme.dart';
import '../models/post.dart';
import '../models/comment.dart';

class PostDetailScreen extends StatefulWidget {
  const PostDetailScreen({super.key, this.postId});

  static const String routeName = '/post-detail';

  final String? postId;

  @override
  State<PostDetailScreen> createState() => _PostDetailScreenState();
}

class _PostDetailScreenState extends State<PostDetailScreen> {
  final _commentController = TextEditingController();
  final List<Comment> _comments = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadComments();
  }

  Future<void> _loadComments() async {
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(seconds: 1));
    setState(() => _isLoading = false);
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: WesalTheme.background,
      appBar: AppBar(
        title: const Text('تفاصيل المنشور'),
        actions: [
          IconButton(
            icon: const Icon(Icons.bookmark_outline),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.share_outlined),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          // محتوى المنشور
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // رأس المنشور
                  Row(
                    children: [
                      const CircleAvatar(
                        backgroundColor: WesalTheme.accentLight,
                        child: Icon(Icons.person, color: WesalTheme.accent),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text(
                            'كاتب المنشور',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: WesalTheme.primary,
                            ),
                          ),
                          Text(
                            'منذ ساعة',
                            style: TextStyle(fontSize: 12, color: WesalTheme.gray),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // المحتوى
                  const Text(
                    'هذا نص تجريبي لمحتوى المنشور. يمكنك عرض التفاصيل الكاملة للمنشور هنا مع جميع التعليقات والتفاعلات.',
                    style: TextStyle(
                      fontSize: 16,
                      height: 1.7,
                      color: WesalTheme.black,
                    ),
                  ),
                  const Divider(height: 32),

                  // التعليقات
                  Row(
                    children: const [
                      Text(
                        'التعليقات',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          color: WesalTheme.primary,
                        ),
                      ),
                      SizedBox(width: 8),
                      Text(
                        '(0)',
                        style: TextStyle(color: WesalTheme.gray),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  _isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : _comments.isEmpty
                          ? _buildEmptyComments()
                          : ListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: _comments.length,
                              itemBuilder: (context, index) {
                                return _buildCommentCard(_comments[index]);
                              },
                            ),
                ],
              ),
            ),
          ),

          // شريط إضافة تعليق
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: WesalTheme.surface,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 8,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _commentController,
                      textDirection: TextDirection.rtl,
                      decoration: InputDecoration(
                        hintText: 'أضف تعليقاً...',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                        filled: true,
                        fillColor: WesalTheme.background,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 12,
                        ),
                      ),
                      onSubmitted: (_) {},
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    decoration: const BoxDecoration(
                      color: WesalTheme.accent,
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.send, color: Colors.white),
                      onPressed: () {},
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyComments() {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 32),
      child: Center(
        child: Column(
          children: [
            Icon(Icons.chat_bubble_outline, size: 48, color: WesalTheme.gray),
            SizedBox(height: 12),
            Text(
              'لا توجد تعليقات بعد',
              style: TextStyle(color: WesalTheme.darkGray),
            ),
            Text(
              'كن أول من يعلق!',
              style: TextStyle(fontSize: 13, color: WesalTheme.gray),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCommentCard(Comment comment) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const CircleAvatar(
            radius: 18,
            backgroundColor: WesalTheme.accentLight,
            child: Icon(Icons.person, size: 18, color: WesalTheme.accent),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: WesalTheme.surface,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    comment.authorDisplay ?? 'مستخدم',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                      color: WesalTheme.primary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    comment.content,
                    style: const TextStyle(
                      fontSize: 14,
                      height: 1.5,
                      color: WesalTheme.black,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    comment.timeAgo,
                    style: const TextStyle(fontSize: 11, color: WesalTheme.gray),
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
