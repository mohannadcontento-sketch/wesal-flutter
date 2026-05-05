import 'package:flutter/material.dart';
import '../config/theme.dart';
import '../models/post.dart';

/// الشاشة الرئيسية مع أقسام المجتمع
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  int _currentIndex = 0;
  final List<Post> _posts = [];

  final List<Map<String, dynamic>> _sections = [
    {'icon': Icons.forum_outlined, 'label': 'المجتمع', 'color': WesalTheme.accent},
    {'icon': Icons.auto_awesome, 'label': 'الإلهام', 'color': WesalTheme.warning},
    {'icon': Icons.shield_outlined, 'label': 'التواصل', 'color': WesalTheme.success},
    {'icon': Icons.health_and_safety_outlined, 'label': 'الصحة', 'color': WesalTheme.secondary},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: WesalTheme.background,
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: WesalTheme.accent.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.favorite,
                color: WesalTheme.accent,
                size: 20,
              ),
            ),
            const SizedBox(width: 10),
            const Text('وصال'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {
              Navigator.of(context).pushNamed('/notifications');
            },
          ),
          IconButton(
            icon: const Icon(Icons.bookmark_outline),
            onPressed: () {
              Navigator.of(context).pushNamed('/bookmarks');
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        color: WesalTheme.accent,
        onRefresh: () async {
          // TODO: تحديث المنشورات
          await Future.delayed(const Duration(seconds: 1));
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // شريط الأقسام
              _buildSectionsBar(),

              // ترحيب
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'مرحباً بك في مجتمع وصال 💙',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: WesalTheme.primary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'أنت لست وحدك، دعنا نساعدك',
                      style: TextStyle(
                        fontSize: 14,
                        color: WesalTheme.darkGray,
                      ),
                    ),
                  ],
                ),
              ),

              // المنشورات
              _posts.isEmpty
                  ? _buildEmptyState()
                  : _buildPostsList(),

              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.of(context).pushNamed('/create-post');
        },
        backgroundColor: WesalTheme.accent,
        icon: const Icon(Icons.edit, color: Colors.white),
        label: const Text(
          'منشور جديد',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildSectionsBar() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: WesalTheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: List.generate(_sections.length, (index) {
          final section = _sections[index];
          final isSelected = _currentIndex == index;
          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _currentIndex = index),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: isSelected
                      ? WesalTheme.primary
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      section['icon'] as IconData,
                      color: isSelected ? Colors.white : (section['color'] as Color),
                      size: 22,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      section['label'] as String,
                      style: TextStyle(
                        color: isSelected ? Colors.white : WesalTheme.darkGray,
                        fontSize: 11,
                        fontWeight:
                            isSelected ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.all(40),
      child: Column(
        children: [
          Icon(
            Icons.forum_outlined,
            size: 80,
            color: WesalTheme.gray.withOpacity(0.5),
          ),
          const SizedBox(height: 24),
          const Text(
            'لا توجد منشورات بعد',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: WesalTheme.darkGray,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'كن أول من يشارك في المجتمع!',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: WesalTheme.gray,
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.of(context).pushNamed('/create-post');
            },
            icon: const Icon(Icons.edit),
            label: const Text('أنشئ أول منشور'),
            style: ElevatedButton.styleFrom(
              backgroundColor: WesalTheme.accent,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPostsList() {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _posts.length,
      itemBuilder: (context, index) {
        final post = _posts[index];
        return _buildPostCard(post);
      },
    );
  }

  Widget _buildPostCard(Post post) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: WesalTheme.accentLight,
                  child: Text(
                    post.displayAuthor.isNotEmpty ? post.displayAuthor[0] : 'م',
                    style: const TextStyle(
                      color: WesalTheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        post.displayAuthor,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: WesalTheme.primary,
                        ),
                      ),
                      Text(
                        post.timeAgo,
                        style: const TextStyle(
                          fontSize: 12,
                          color: WesalTheme.gray,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (post.moods != null && post.moods!.isNotEmpty) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: post.moods!
                    .map((mood) => Chip(
                          label: Text(mood, style: const TextStyle(fontSize: 12)),
                          backgroundColor: WesalTheme.accentLight,
                          visualDensity: VisualDensity.compact,
                          padding: EdgeInsets.zero,
                        ))
                    .toList(),
              ),
            ],
            const SizedBox(height: 12),
            Text(
              post.content,
              style: const TextStyle(
                fontSize: 15,
                height: 1.6,
                color: WesalTheme.black,
              ),
            ),
            const Divider(height: 32),
            Row(
              children: [
                _buildActionButton(
                  icon: Icons.favorite_border,
                  label: '${post.reactionCount ?? 0}',
                ),
                const SizedBox(width: 16),
                _buildActionButton(
                  icon: Icons.chat_bubble_outline,
                  label: '${post.commentCount ?? 0}',
                ),
                const Spacer(),
                _buildActionButton(
                  icon: Icons.bookmark_border,
                  label: '',
                ),
                _buildActionButton(
                  icon: Icons.share_outlined,
                  label: '',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () {},
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 20, color: WesalTheme.darkGray),
            if (label.isNotEmpty) ...[
              const SizedBox(width: 4),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 13,
                  color: WesalTheme.darkGray,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNav() {
    return BottomNavigationBar(
      currentIndex: _currentIndex,
      onTap: (index) {
        if (index == 2) {
          Navigator.of(context).pushNamed('/doctors');
          return;
        }
        if (index == 3) {
          Navigator.of(context).pushNamed('/profile');
          return;
        }
        setState(() => _currentIndex = index);
      },
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.home_outlined),
          activeIcon: Icon(Icons.home),
          label: 'الرئيسية',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.forum_outlined),
          activeIcon: Icon(Icons.forum),
          label: 'المجتمع',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.medical_services_outlined),
          activeIcon: Icon(Icons.medical_services),
          label: 'الأطباء',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.person_outline),
          activeIcon: Icon(Icons.person),
          label: 'حسابي',
        ),
      ],
    );
  }
}
