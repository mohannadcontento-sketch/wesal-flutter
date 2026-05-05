import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';

/// شاشة التحقق من البريد الإلكتروني عبر رمز OTP
class VerifyScreen extends StatefulWidget {
  static const String routeName = '/verify';

  final String email;

  const VerifyScreen({
    super.key,
    required this.email,
  });

  @override
  State<VerifyScreen> createState() => _VerifyScreenState();
}

class _VerifyScreenState extends State<VerifyScreen> with TickerProviderStateMixin {
  // 6 OTP controllers
  final List<TextEditingController> _otpControllers =
      List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());

  bool _isVerifying = false;
  bool _isResending = false;
  String _errorMessage = '';
  String _successMessage = '';

  // Countdown timer
  int _resendCountdown = 60;
  Timer? _countdownTimer;
  bool _canResend = false;

  // Animation
  late AnimationController _headerController;
  late Animation<Offset> _headerSlideAnimation;
  late Animation<double> _headerFadeAnimation;

  @override
  void initState() {
    super.initState();

    _headerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _headerSlideAnimation = Tween<Offset>(
      begin: const Offset(0, -0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _headerController,
      curve: Curves.easeOut,
    ));

    _headerFadeAnimation = CurvedAnimation(
      parent: _headerController,
      curve: Curves.easeIn,
    );

    _headerController.forward();

    // Auto-focus first field
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNodes[0].requestFocus();
    });

    _startCountdown();
  }

  void _startCountdown() {
    _canResend = false;
    _resendCountdown = 60;

    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        _resendCountdown--;
        if (_resendCountdown <= 0) {
          _canResend = true;
          timer.cancel();
        }
      });
    });
  }

  Future<void> _handleResend() async {
    if (!_canResend || _isResending) return;

    setState(() {
      _isResending = true;
      _errorMessage = '';
      _successMessage = '';
    });

    try {
      final apiService = ApiService();
      await apiService.resendOtp(widget.email);

      if (!mounted) return;
      setState(() {
        _successMessage = 'تم إعادة إرسال الرمز بنجاح';
        _errorMessage = '';
      });

      // Clear OTP fields and refocus
      for (final controller in _otpControllers) {
        controller.clear();
      }
      _focusNodes[0].requestFocus();

      _startCountdown();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'فشل إعادة الإرسال. يرجى المحاولة لاحقاً';
        _successMessage = '';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isResending = false;
        });
      }
    }
  }

  Future<void> _handleVerify() async {
    final otp = _otpControllers.map((c) => c.text).join();

    if (otp.length < 6) {
      setState(() {
        _errorMessage = 'يرجى إدخال الرمز كاملاً';
        _successMessage = '';
      });
      return;
    }

    setState(() {
      _isVerifying = true;
      _errorMessage = '';
      _successMessage = '';
    });

    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    try {
      final result = await authProvider.verifyOtp(
        email: widget.email,
        otp: otp,
      );

      if (!mounted) return;

      if (result.success) {
        setState(() {
          _successMessage = 'تم التحقق بنجاح! جارٍ التحويل...';
        });

        // Short delay before navigation so user sees the success message
        await Future.delayed(const Duration(milliseconds: 800));

        if (!mounted) return;
        Navigator.pushReplacementNamed(context, '/main');
      } else {
        setState(() {
          _errorMessage =
              result.error ?? 'الرمز غير صحيح. يرجى المحاولة مرة أخرى';
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'حدث خطأ أثناء التحقق. يرجى المحاولة لاحقاً';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isVerifying = false;
        });
      }
    }
  }

  void _onOtpFieldChanged(int index, String value) {
    if (value.isNotEmpty && index < 5) {
      // Move to next field
      _focusNodes[index + 1].requestFocus();
    }
  }

  void _onOtpKeyPressed(int index, KeyEvent event) {
    // Handle backspace to go to previous field
    if (event.logicalKey == LogicalKeyboardKey.backspace &&
        _otpControllers[index].text.isEmpty &&
        index > 0) {
      _focusNodes[index - 1].requestFocus();
      _otpControllers[index - 1].selection = TextSelection.fromPosition(
        TextPosition(offset: _otpControllers[index - 1].text.length),
      );
    }
  }

  @override
  void dispose() {
    for (final controller in _otpControllers) {
      controller.dispose();
    }
    for (final node in _focusNodes) {
      node.dispose();
    }
    _countdownTimer?.cancel();
    _headerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Size screenSize = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: const Color(0xFFf8f5f0),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // ─── Header with accent color ───
              SlideTransition(
                position: _headerSlideAnimation,
                child: FadeTransition(
                  opacity: _headerFadeAnimation,
                  child: Container(
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      color: Color(0xFF73b3ce),
                      borderRadius: BorderRadius.only(
                        bottomLeft: Radius.circular(40),
                        bottomRight: Radius.circular(40),
                      ),
                    ),
                    padding: EdgeInsets.only(
                      top: screenSize.height * 0.06,
                      bottom: 44,
                      left: 24,
                      right: 24,
                    ),
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.mark_email_read_outlined,
                            color: Color(0xFF172a39),
                            size: 44,
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'تحقق من بريدك الإلكتروني',
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF172a39),
                          ),
                          textDirection: TextDirection.rtl,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'تم إرسال رمز التحقق إلى\n${widget.email}',
                          style: const TextStyle(
                            fontSize: 14,
                            color: Color(0xFF172a39),
                            height: 1.6,
                          ),
                          textDirection: TextDirection.rtl,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 40),

              // ─── OTP Input Fields ───
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 28),
                child: Directionality(
                  textDirection: TextDirection.ltr,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(6, (index) {
                      return Container(
                        margin: EdgeInsets.symmetric(
                          horizontal: index == 2 ? 8 : 4,
                        ),
                        width: 48,
                        height: 58,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: _errorMessage.isNotEmpty
                                ? const Color(0xFFd32f2f)
                                : const Color(0xFFe0e0e0),
                            width: _focusNodes[index].hasFocus ? 2 : 1,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.04),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: TextField(
                          controller: _otpControllers[index],
                          focusNode: _focusNodes[index],
                          keyboardType: TextInputType.number,
                          textAlign: TextAlign.center,
                          maxLength: 1,
                          onChanged: (value) => _onOtpFieldChanged(index, value),
                          onSubmitted: (_) {
                            if (index == 5) _handleVerify();
                          },
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF172a39),
                          ),
                          decoration: const InputDecoration(
                            counterText: '',
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(vertical: 14),
                          ),
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                        ),
                      );
                    }),
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // ─── Error / Success Messages ───
              if (_errorMessage.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 36),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFd32f2f).withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: const Color(0xFFd32f2f).withValues(alpha: 0.3),
                      ),
                    ),
                    child: Row(
                      textDirection: TextDirection.rtl,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          color: Color(0xFFd32f2f),
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            _errorMessage,
                            style: const TextStyle(
                              color: Color(0xFFd32f2f),
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                            textDirection: TextDirection.rtl,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              if (_successMessage.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 36),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2e7d32).withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: const Color(0xFF2e7d32).withValues(alpha: 0.3),
                      ),
                    ),
                    child: Row(
                      textDirection: TextDirection.rtl,
                      children: [
                        const Icon(
                          Icons.check_circle_outline,
                          color: Color(0xFF2e7d32),
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            _successMessage,
                            style: const TextStyle(
                              color: Color(0xFF2e7d32),
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                            textDirection: TextDirection.rtl,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              const SizedBox(height: 20),

              // ─── Resend Code ───
            Directionality(
              textDirection: TextDirection.rtl,
              child: _canResend
                  ? TextButton(
                      onPressed: _isResending ? null : _handleResend,
                      child: _isResending
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Color(0xFF508992),
                                ),
                              ),
                            )
                          : const Text(
                              'إعادة إرسال الرمز',
                              style: TextStyle(
                                color: Color(0xFF508992),
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                    )
                  : Text(
                      'إعادة الإرسال خلال $_resendCountdown ثانية',
                      style: const TextStyle(
                        color: Color(0xFF999999),
                        fontSize: 14,
                      ),
                    ),
            ),

              const SizedBox(height: 32),

              // ─── Verify Button ───
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 28),
                child: SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _isVerifying ? null : _handleVerify,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF172a39),
                      foregroundColor: Colors.white,
                      disabledBackgroundColor:
                          const Color(0xFF172a39).withValues(alpha: 0.6),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 0,
                    ),
                    child: _isVerifying
                        ? const SizedBox(
                            width: 28,
                            height: 28,
                            child: CircularProgressIndicator(
                              strokeWidth: 3,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                          )
                        : const Text(
                            'تحقق',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // ─── Back to login ───
              TextButton(
                onPressed: () {
                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    '/login',
                    (route) => false,
                  );
                },
                child: const Text(
                  'العودة لتسجيل الدخول',
                  style: TextStyle(
                    color: Color(0xFF508992),
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                  textDirection: TextDirection.rtl,
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
