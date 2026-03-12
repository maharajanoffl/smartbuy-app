import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';
import '../services/auth_service.dart';
import 'home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _fade;
  late Animation<Offset> _slide;
  bool _isLoading = false;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900));
    _fade = Tween<double>(begin: 0, end: 1)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
    _slide = Tween<Offset>(begin: const Offset(0, 0.12), end: Offset.zero)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic));
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _signInWithGoogle() async {
    setState(() {
      _isLoading = true;
      _error = '';
    });

    final success = await AuthService.signInWithGoogle();
    if (!mounted) return;

    if (success) {
      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          pageBuilder: (_, __, ___) => const HomeScreen(),
          transitionsBuilder: (_, anim, __, child) =>
              FadeTransition(opacity: anim, child: child),
          transitionDuration: const Duration(milliseconds: 400),
        ),
      );
    } else {
      setState(() {
        _isLoading = false;
        _error = 'Sign-in cancelled. Please try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: FadeTransition(
        opacity: _fade,
        child: SlideTransition(
          position: _slide,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Column(
                children: [
                  const Spacer(flex: 2),

                  // ── Logo ────────────────────────────────────────────
                  Container(
                    width: 88,
                    height: 88,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppColors.accent, Color(0xFFFF4500)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.accent.withOpacity(0.45),
                          blurRadius: 36,
                          offset: const Offset(0, 12),
                        )
                      ],
                    ),
                    child: const Center(
                        child: Text('🛒', style: TextStyle(fontSize: 42))),
                  ),
                  const SizedBox(height: 24),

                  // ── App name ────────────────────────────────────────
                  RichText(
                    text: TextSpan(
                      style: GoogleFonts.syne(
                          fontSize: 34, fontWeight: FontWeight.w800),
                      children: const [
                        TextSpan(
                            text: 'Smart',
                            style: TextStyle(color: AppColors.textColor)),
                        TextSpan(
                            text: 'Buy',
                            style: TextStyle(color: AppColors.accent)),
                        TextSpan(
                            text: ' AI',
                            style: TextStyle(
                                color: AppColors.accent2, fontSize: 22)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'AI-powered Best Deal Finder',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: AppColors.muted, fontSize: 14, height: 1.5),
                  ),
                  const SizedBox(height: 48),

                  // ── Feature chips ────────────────────────────────────
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    alignment: WrapAlignment.center,
                    children: const [
                      _FeatureChip('🤖', 'AI Analysis'),
                      _FeatureChip('🇮🇳', 'India Deals'),
                      _FeatureChip('🌐', 'Global Search'),
                      _FeatureChip('🏆', 'Best Price'),
                    ],
                  ),

                  const Spacer(flex: 3),

                  // ── Error message ────────────────────────────────────
                  if (_error.isNotEmpty)
                    Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.red.withOpacity(0.1),
                        border: Border.all(
                            color: AppColors.red.withOpacity(0.3)),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(_error,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              color: AppColors.red, fontSize: 13)),
                    ),

                  // ── Google Sign-In button ────────────────────────────
                  GestureDetector(
                    onTap: _isLoading ? null : _signInWithGoogle,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      decoration: BoxDecoration(
                        color: _isLoading
                            ? Colors.white.withOpacity(0.08)
                            : Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: _isLoading
                            ? []
                            : [
                                BoxShadow(
                                    color: Colors.white.withOpacity(0.12),
                                    blurRadius: 20,
                                    offset: const Offset(0, 6))
                              ],
                      ),
                      child: _isLoading
                          ? const Center(
                              child: SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                    color: AppColors.accent,
                                    strokeWidth: 2.5),
                              ),
                            )
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                // Google G logo
                                Container(
                                  width: 22,
                                  height: 22,
                                  decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: SweepGradient(colors: [
                                      Color(0xFF4285F4),
                                      Color(0xFF34A853),
                                      Color(0xFFFBBC05),
                                      Color(0xFFEA4335),
                                      Color(0xFF4285F4),
                                    ]),
                                  ),
                                  child: const Center(
                                    child: Text('G',
                                        style: TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w800,
                                            fontSize: 13)),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  kIsWeb
                                      ? 'Continue with Google'
                                      : 'Sign in with Google',
                                  style: GoogleFonts.dmSans(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                      color: const Color(0xFF1A1A2E)),
                                ),
                              ],
                            ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  Text(
                    'Your searches and AI results\nare private and secure.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: AppColors.muted, fontSize: 12, height: 1.6),
                  ),

                  const SizedBox(height: 36),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FeatureChip extends StatelessWidget {
  final String emoji;
  final String label;
  const _FeatureChip(this.emoji, this.label);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 14)),
          const SizedBox(width: 6),
          Text(label,
              style: const TextStyle(
                  color: AppColors.textColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}
