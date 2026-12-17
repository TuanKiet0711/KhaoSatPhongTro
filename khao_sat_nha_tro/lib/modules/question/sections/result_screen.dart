import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:khao_sat_nha_tro/modules/question/question_controller.dart';
import 'package:khao_sat_nha_tro/shared/constants/app_colors.dart';
import 'package:khao_sat_nha_tro/shared/widgets/figma_button.dart';

/// Khớp Figma Screen 6 • Đã gửi phiếu & Screen 7 • Đã lưu bản nháp
class SurveyResultSection extends GetView<QuestionController> {
  final bool isDraftSaved;

  const SurveyResultSection({
    super.key,
    required this.isDraftSaved,
  });

  @override
  Widget build(BuildContext context) {
    final houseName = controller.tenNhaTroCtrl.text.trim().isEmpty
        ? 'Nhà trọ mới'
        : controller.tenNhaTroCtrl.text.trim();

    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 24, 22, 20),
      child: Obx(
        () => Column(
          children: [
            const Spacer(flex: 2),
            Container(
              width: 128,
              height: 128,
              decoration: const BoxDecoration(
                color: AppColors.primaryLight,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: const Text(
                '✓',
                style: TextStyle(
                  fontSize: 64,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                  height: 1,
                ),
              ),
            ),
            const SizedBox(height: 32),
            Text(
              isDraftSaved ? 'Đã lưu bản nháp' : 'Đã gửi phiếu',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              houseName,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              isDraftSaved
                  ? 'Bạn có thể quay lại để điền tiếp.'
                  : (controller.lastSubmitMessage.value.isNotEmpty
                      ? controller.lastSubmitMessage.value
                      : 'Phiếu khảo sát đã được ghi nhận.'),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 17,
                color: AppColors.textSecondary,
                height: 1.4,
              ),
            ),
            const Spacer(flex: 3),
            FigmaButton(
              label: isDraftSaved ? 'Tiếp tục điền' : 'Tạo phiếu mới',
              height: 60,
              onPressed: isDraftSaved
                  ? controller.continueEditingDraft
                  : controller.startNewSurveyFromResult,
            ),
            const SizedBox(height: 16),
            FigmaButton(
              label: 'Về trang chủ',
              variant: FigmaButtonVariant.outlined,
              height: 60,
              onPressed: () => controller.navigateMainTab(0),
            ),
          ],
        ),
      ),
    );
  }
}
