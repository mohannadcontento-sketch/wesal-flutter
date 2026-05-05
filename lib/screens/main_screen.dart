import 'package:flutter/material.dart';
import 'home_screen.dart';
import 'community_screen.dart';
import 'chat_list_screen.dart';
import 'profile_screen.dart';
import 'doctors_screen.dart';

// ─── Brand Colors ────────────────────────────────────────────────────────────
class _WesalColors {
  static const Color primary = Color(0xFF172a39);
  static const Color accent = Color(0xFF73b3ce);
  static const Color accentLight = Color(0xFFd6f3f4);
  static const Color warm = Color(0xFFf8f5f0);
  static const Color secondary = Color(0xFF004346);
  static const Color accentDark = Color(0xFF508992);
}

// ─── Tab definition ─────────────────────────────────────────────────────────
class _NavBarTab {
  final Widget screen;
  final String label;
  final IconData icon;
  final IconData activeIcon;

  const _NavBarTab({
    required this.screen,
    required this.label,
    required this.icon,
    required this.activeIcon,
  });
}

// ─── Main Screen ────────────────────────────────────────────────────────────
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  static const String routeName = '/main';

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  late final List<_NavBarTab> _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = const [
      _NavBarTab(
        screen: HomeScreen(),
        label: 'الرئيسية',
        icon: Icons.home_outlined,
        activeIcon: Icons.home_rounded,
      ),
      _NavBarTab(
        screen: CommunityScreen(),
        label: 'المجتمع',
        icon: Icons.people_outline_rounded,
        activeIcon: Icons.people_rounded,
      ),
      _NavBarTab(
        screen: DoctorsScreen(),
        label: 'الأطباء',
        icon: Icons.medical_services_outlined,
        activeIcon: Icons.medical_services_rounded,
      ),
      _NavBarTab(
        screen: ChatListScreen(),
        label: 'الدردشة',
        icon: Icons.chat_bubble_outline_rounded,
        activeIcon: Icons.chat_bubble_rounded,
      ),
      _NavBarTab(
        screen: ProfileScreen(),
        label: 'حسابي',
        icon: Icons.person_outline_rounded,
        activeIcon: Icons.person_rounded,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _WesalColors.warm,
      body: IndexedStack(
        index: _selectedIndex,
        children: _tabs.map((tab) => tab.screen).toList(),
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 12,
            offset: const Offset(0, -4),
          ),
        ],
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: (index) => setState(() => _selectedIndex = index),
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          selectedItemColor: _WesalColors.primary,
          unselectedItemColor: Colors.grey.shade400,
          selectedFontSize: 11,
          unselectedFontSize: 11,
          selectedLabelStyle: const TextStyle(
              fontWeight: FontWeight.bold, height: 1.8),
          unselectedLabelStyle: const TextStyle(height: 1.8),
          elevation: 0,
          items: _tabs.map((tab) {
            final isSelected = _tabs.indexOf(tab) == _selectedIndex;
            return BottomNavigationBarItem(
              icon: Icon(
                isSelected ? tab.activeIcon : tab.icon,
                size: isSelected ? 26 : 24,
              ),
              label: tab.label,
            );
          }).toList(),
        ),
      ),
    );
  }
}
