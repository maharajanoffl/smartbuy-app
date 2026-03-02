import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';
import '../models/product_model.dart';

class WinnerBanner extends StatelessWidget {
  final WinnerData winner;
  const WinnerBanner({super.key, required this.winner});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [AppColors.accent.withOpacity(0.12), AppColors.accent2.withOpacity(0.06)]),
        border:       Border.all(color: AppColors.accent, width: 2),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [AppColors.accent, Color(0xFFFF4500)]),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text('🏆 BEST DEAL',
              style: GoogleFonts.syne(fontSize: 10, fontWeight: FontWeight.w800, color: Colors.white, letterSpacing: 1)),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Container(
                width: 52, height: 52,
                decoration: BoxDecoration(color: AppColors.surface2, borderRadius: BorderRadius.circular(12)),
                child: Center(child: Text(winner.emoji, style: const TextStyle(fontSize: 24))),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(winner.title, style: GoogleFonts.syne(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textColor), maxLines: 2, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 3),
                  Text(winner.sub, style: const TextStyle(color: AppColors.muted, fontSize: 11)),
                ]),
              ),
              const SizedBox(width: 8),
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Text(winner.price, style: GoogleFonts.syne(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.green)),
                Text(winner.save, style: const TextStyle(color: AppColors.accent2, fontSize: 10, fontWeight: FontWeight.w600), textAlign: TextAlign.right),
              ]),
            ],
          ),
        ],
      ),
    );
  }
}
