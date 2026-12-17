import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:khao_sat_nha_tro/modules/question/question_controller.dart';
import 'package:khao_sat_nha_tro/shared/constants/app_colors.dart';
import 'package:khao_sat_nha_tro/shared/constants/enums.dart';
import 'package:khao_sat_nha_tro/shared/utils/validator.dart';
import 'package:khao_sat_nha_tro/shared/widgets/figma_button.dart';
import 'package:khao_sat_nha_tro/shared/widgets/figma_step_header.dart';

/// Khớp Figma Screen 5 • Kiểm tra phiếu
class Step4ReviewSection extends GetView<QuestionController> {
  const Step4ReviewSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(22, 12, 22, 24),
            child: Obx(
              () => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FigmaStepHeader(
                    currentStep: 4,
                    title: 'Kiểm tra phiếu',
                    onBack: controller.prevStep,
                    onSaveDraft: controller.saveDraftAndShowScreen,
                  ),
                  const SizedBox(height: 20),

                  _ReviewCard(
                    title: 'Địa chỉ nhà trọ',
                    onEdit: () => controller.jumpToStep(1),
                    lines: [
                      controller.tenNhaTroCtrl.text.trim(),
                      controller.diaChiCtrl.text.trim(),
                      controller.selectedKhuVucLabel,
                      '${LoaiHinhNhaTro.label(controller.loaiHinh.value)}  •  ${controller.quyMoLabel}',
                    ],
                  ),
                  const SizedBox(height: 14),

                  _ReviewCard(
                    title: 'Thông tin phòng',
                    onEdit: () => controller.jumpToStep(2),
                    lines: [
                      '${AppValidator.formatCurrency(controller.effectiveGiaThue)} đồng/tháng',
                      '${controller.dienTichLabel}  •  Tối đa ${controller.soNguoiToiDa.value} người',
                      '${controller.phongTrongLabel}  •  ${controller.cocLabel}',
                      controller.giaDienLabel,
                      controller.giaNuocLabel,
                    ],
                  ),
                  const SizedBox(height: 14),

                  _ReviewCard(
                    title: 'Tiện nghi & Đánh giá',
                    onEdit: () => controller.jumpToStep(3),
                    lines: [
                      ...(controller.selectedAmenitiesPreview.isEmpty
                          ? ['Chưa chọn tiện nghi']
                          : controller.selectedAmenitiesPreview),
                      'An ninh: ${controller.ratingLabel(controller.mucDoAnNinh.value)}',
                      'Vệ sinh: ${controller.ratingLabel(controller.danhGiaVeSinh.value)}',
                      if (controller.ghiChuCtrl.text.trim().isNotEmpty)
                        'Ghi chú: ${controller.ghiChuCtrl.text.trim()}',
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(22, 8, 22, 16),
          child: FigmaButton(
            label: 'Gửi phiếu khảo sát',
            height: 60,
            onPressed: controller.submitSurvey,
          ),
        ),
      ],
    );
  }
}

class _ReviewCard extends StatelessWidget {
  final String title;
  final List<String> lines;
  final VoidCallback onEdit;

  const _ReviewCard({
    required this.title,
    required this.lines,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderReviewCard, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              InkWell(
                onTap: onEdit,
                borderRadius: BorderRadius.circular(8),
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  child: Text(
                    'Sửa',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...lines.where((l) => l.isNotEmpty).map(
                (line) => Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    line,
                    style: const TextStyle(
                      fontSize: 16,
                      color: AppColors.textSecondary,
                      height: 1.45,
                    ),
                  ),
                ),
              ),
        ],
      ),
    );
  }
}
