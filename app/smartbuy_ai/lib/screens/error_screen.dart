import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';
import '../services/api_service.dart';
import 'home_screen.dart';

class ErrorScreen extends StatefulWidget {
  const ErrorScreen({super.key});
  @override
  State<ErrorScreen> createState() => _ErrorScreenState();
}

class _ErrorScreenState extends State<ErrorScreen> {
  bool _retrying = false;

  Future<void> _retry() async {
    setState(() => _retrying = true);
    final ok = await ApiService.checkHealth();
    if (!mounted) return;
    setState(() => _retrying = false);
    if (ok) {
      Navigator.pushReplacement(context,
        MaterialPageRoute(builder: (_) => const HomeScreen()));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('🔌', style: TextStyle(fontSize: 64)),
              const SizedBox(height: 20),
              Text('Backend Connect ஆகலை!',
                style: GoogleFonts.syne(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.textColor)),
              const SizedBox(height: 12),
              Text(
                'VS Code-ல் backend terminal திற்\nnpm run dev run பண்ணிட்டு retry பண்ணு',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.muted, fontSize: 14, height: 1.6),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surface, borderRadius: BorderRadius.circular(10),
                ),
                child: Text('http://10.0.2.2:3000',
                  style: TextStyle(color: AppColors.accent, fontFamily: 'monospace', fontSize: 13)),
              ),
              const SizedBox(height: 32),
              GestureDetector(
                onTap: _retrying ? null : _retry,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [AppColors.accent, Color(0xFFFF4500)]),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: _retrying
                    ? const SizedBox(width: 20, height: 20,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : Text('🔄 Retry', style: GoogleFonts.syne(color: Colors.white, fontWeight: FontWeight.w700)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
