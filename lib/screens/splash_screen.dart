import 'package:flutter/material.dart';
import '../config/theme.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';

/// شاشة البداية مع شعار وصال
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    // Start fade-in
    Future.delayed(const Duration(milliseconds: 100), () {
      if (mounted) setState(() => _visible = true);
    });
    // Navigate after delay
    _navigateAfterDelay();
  }

  Future<void> _navigateAfterDelay() async {
    await Future.delayed(const Duration(seconds: 2, milliseconds: 500));

    if (!mounted) return;

    final apiService = Provider.of<ApiService>(context, listen: false);
    final loggedIn = await apiService.isLoggedIn();

    if (mounted) {
      Navigator.of(context).pushReplacementNamed(
        loggedIn ? '/main' : '/login',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: WesalTheme.primary,
      body: Center(
        child: AnimatedOpacity(
          opacity: _visible ? 1.0 : 0.0,
          duration: const Duration(milliseconds: 800),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: WesalTheme.accent.withOpacity(0.15),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: WesalTheme.accent,
                    width: 2,
                  ),
                ),
                child: const Icon(
                  Icons.favorite,
                  color: WesalTheme.accent,
                  size: 56,
                ),
              ),
              const SizedBox(height: 32),
              const Text(
                'وصال',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 42,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'منصة الصحة النفسية',
                style: TextStyle(
                  color: WesalTheme.accent.withOpacity(0.8),
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 48),
              SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: WesalTheme.accent.withOpacity(0.6),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
