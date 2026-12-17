import 'package:flutter/material.dart';
import 'package:khao_sat_nha_tro/shared/constants/app_colors.dart';

class FigmaStepHeader extends StatelessWidget {
  final int currentStep; // 1, 2, 3, or 4 (review)
  final String title;
  final String? subtitle;
  final VoidCallback onBack;
  final VoidCallback onSaveDraft;

  const FigmaStepHeader({
    super.key,
    required this.currentStep,
    required this.title,
    this.subtitle,
    required this.onBack,
    required this.onSaveDraft,
  });

  String get _stepLabel {
    if (currentStep >= 4) return 'Đã điền đủ 3 bước';
    return 'Bước $currentStep / 3';
  }

  @override
  Widget build(BuildContext context) {
    final filledSegments = currentStep >= 4 ? 3 : currentStep.clamp(1, 3);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            InkWell(
              onTap: onBack,
              borderRadius: BorderRadius.circular(10),
              child: const Padding(
                padding: EdgeInsets.symmetric(vertical: 8, horizontal: 2),
                child: Text(
                  '←  Quay lại',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ),
            InkWell(
              onTap: onSaveDraft,
              borderRadius: BorderRadius.circular(10),
              child: const Padding(
                padding: EdgeInsets.symmetric(vertical: 8, horizontal: 6),
                child: Text(
                  'Lưu nháp',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          _stepLabel,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: List.generate(3, (index) {
            final isActive = index < filledSegments;
            return Expanded(
              child: Container(
                height: 8,
                margin: EdgeInsets.only(right: index < 2 ? 8 : 0),
                decoration: BoxDecoration(
                  color: isActive ? AppColors.primary : AppColors.progressInactive,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 18),
        Text(
          title,
          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
            height: 1.18,
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 8),
          Text(
            subtitle!,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w400,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ],
    );
  }
}
