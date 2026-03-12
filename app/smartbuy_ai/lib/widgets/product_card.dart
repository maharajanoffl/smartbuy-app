import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../constants/app_colors.dart';
import '../models/product_model.dart';

class ProductCard extends StatelessWidget {
  final ProductData product;
  final bool isBest;
  const ProductCard({super.key, required this.product, this.isBest = false});

  Color get _scoreColor {
    if (product.score >= 90) return AppColors.green;
    if (product.score >= 75) return AppColors.blue;
    if (product.score >= 55) return AppColors.accent2;
    return AppColors.accent;
  }

  Future<void> _openLink(BuildContext context) async {
    final link = product.link.trim();
    if (link.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Product link available இல்ல. Search result refresh பண்ணு.'),
          backgroundColor: AppColors.surface2,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
      return;
    }
    final uri = Uri.tryParse(link);
    if (uri == null) return;
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Cannot open: $link'),
            backgroundColor: AppColors.red.withOpacity(0.8),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color:        isBest ? AppColors.green.withOpacity(0.04) : AppColors.surface,
        border:       Border.all(color: isBest ? AppColors.green : AppColors.border, width: isBest ? 1.5 : 1),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Top
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Row(children: [
            Text(product.emoji, style: const TextStyle(fontSize: 20)),
            const SizedBox(width: 8),
            Text(product.platform, style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.textColor, fontSize: 14)),
          ]),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            decoration: BoxDecoration(
              color:        _scoreColor.withOpacity(0.12),
              border:       Border.all(color: _scoreColor.withOpacity(0.25)),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text('${product.score}/100',
              style: GoogleFonts.syne(fontSize: 11, fontWeight: FontWeight.w700, color: _scoreColor)),
          ),
        ]),
        const SizedBox(height: 10),

        // Name
        Text(product.name, style: GoogleFonts.syne(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textColor)),
        Text(product.variant, style: const TextStyle(color: AppColors.muted, fontSize: 11)),
        const SizedBox(height: 10),

        // Price
        Wrap(crossAxisAlignment: WrapCrossAlignment.center, spacing: 8, children: [
          Text(product.price, style: GoogleFonts.syne(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.textColor)),
          Text(product.original, style: const TextStyle(color: AppColors.muted, fontSize: 11, decoration: TextDecoration.lineThrough)),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
            decoration: BoxDecoration(color: AppColors.green.withOpacity(0.12), borderRadius: BorderRadius.circular(5)),
            child: Text('${product.discount} OFF', style: const TextStyle(color: AppColors.green, fontSize: 10, fontWeight: FontWeight.w700)),
          ),
        ]),
        const SizedBox(height: 12),

        // Metrics
        Row(children: [
          _metric('${product.rating} ★', '${product.reviews}', AppColors.accent2),
          const SizedBox(width: 8),
          _metric('🚚', product.delivery, AppColors.blue),
          const SizedBox(width: 8),
          _metric('${product.score}', 'AI Score', _scoreColor),
        ]),
        const SizedBox(height: 10),

        // Pros/Cons
        Wrap(spacing: 6, runSpacing: 6, children: [
          ...product.pros.map((p) => _tag('✓ $p', AppColors.green)),
          ...product.cons.map((c) => _tag('✗ $c', AppColors.accent)),
        ]),
        const SizedBox(height: 12),

        // ── Buy / View Button (now opens URL) ─────────────────
        GestureDetector(
          onTap: () => _openLink(context),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              gradient: isBest ? const LinearGradient(colors: [AppColors.green, Color(0xFF04B382)]) : null,
              color:        isBest ? null : AppColors.surface2,
              border:       isBest ? null : Border.all(color: AppColors.border),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  isBest ? '🏆 Best Deal — Buy Now' : 'View on ${product.platform} →',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600,
                    color: isBest ? AppColors.bg : AppColors.textColor),
                ),
                const SizedBox(width: 6),
                Icon(
                  Icons.open_in_new_rounded,
                  size: 14,
                  color: isBest ? AppColors.bg : AppColors.muted,
                ),
              ],
            ),
          ),
        ),
      ]),
    );
  }

  Widget _metric(String val, String lbl, Color color) => Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(color: AppColors.surface2, borderRadius: BorderRadius.circular(8)),
      child: Column(children: [
        Text(val, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12, color: color)),
        const SizedBox(height: 2),
        Text(lbl, style: const TextStyle(color: AppColors.muted, fontSize: 9), textAlign: TextAlign.center),
      ]),
    ),
  );

  Widget _tag(String text, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(5)),
    child: Text(text, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w500)),
  );
}
