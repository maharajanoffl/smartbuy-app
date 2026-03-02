import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';

class SearchBarWidget extends StatelessWidget {
  final TextEditingController controller;
  final Function(String) onSearch;
  final bool isLoading;

  const SearchBarWidget({
    super.key,
    required this.controller,
    required this.onSearch,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color:        AppColors.surface,
        border:       Border.all(color: AppColors.border, width: 2),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              enabled:    !isLoading,
              style: const TextStyle(color: AppColors.textColor, fontSize: 14),
              decoration: const InputDecoration(
                hintText:        'Product search பண்ணு...',
                hintStyle:       TextStyle(color: AppColors.muted, fontSize: 13),
                border:          InputBorder.none,
                contentPadding:  EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                prefixIcon:      Icon(Icons.search, color: AppColors.muted, size: 20),
              ),
              onSubmitted: onSearch,
            ),
          ),
          GestureDetector(
            onTap: isLoading ? null : () => onSearch(controller.text),
            child: Container(
              margin: const EdgeInsets.all(6),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              decoration: BoxDecoration(
                gradient:     isLoading ? null : const LinearGradient(colors: [AppColors.accent, Color(0xFFFF4500)]),
                color:        isLoading ? AppColors.surface2 : null,
                borderRadius: BorderRadius.circular(10),
              ),
              child: isLoading
                ? const SizedBox(width: 18, height: 18,
                    child: CircularProgressIndicator(color: AppColors.accent, strokeWidth: 2))
                : Text('ANALYZE',
                    style: GoogleFonts.syne(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12)),
            ),
          ),
        ],
      ),
    );
  }
}
