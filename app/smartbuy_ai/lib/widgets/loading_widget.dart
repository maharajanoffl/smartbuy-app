import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

class LoadingWidget extends StatelessWidget {
  final int step;
  const LoadingWidget({super.key, required this.step});

  static const _steps = [
    '📡  Platforms search பண்றோம்...',
    '💰  Prices compare பண்றோம்...',
    '⭐  Reviews analyze பண்றோம்...',
    '🚚  Delivery & offers check பண்றோம்...',
    '🏆  Best deal pick பண்றோம்...',
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Column(
        children: [
          const SizedBox(
            width: 60, height: 60,
            child: CircularProgressIndicator(color: AppColors.accent, strokeWidth: 3),
          ),
          const SizedBox(height: 16),
          const Text('AI analyze பண்றது...', style: TextStyle(color: AppColors.muted, fontSize: 13)),
          const SizedBox(height: 20),
          ..._steps.asMap().entries.map((e) {
            final isDone   = e.key < step - 1;
            final isActive = e.key == step - 1;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 400),
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.surface,
                border: Border(
                  left: BorderSide(
                    width: 3,
                    color: isDone ? AppColors.green : isActive ? AppColors.accent : AppColors.border,
                  ),
                ),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  if (isDone)   const Icon(Icons.check_circle, color: AppColors.green, size: 16)
                  else if (isActive) const SizedBox(width: 16, height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.accent))
                  else const SizedBox(width: 16),
                  const SizedBox(width: 10),
                  Text(e.value, style: TextStyle(fontSize: 13,
                    color: isActive ? AppColors.textColor : isDone ? AppColors.muted : AppColors.border)),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
