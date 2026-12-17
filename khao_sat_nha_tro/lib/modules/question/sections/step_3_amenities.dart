import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:khao_sat_nha_tro/modules/question/question_controller.dart';
import 'package:khao_sat_nha_tro/shared/constants/app_colors.dart';
import 'package:khao_sat_nha_tro/shared/widgets/figma_button.dart';
import 'package:khao_sat_nha_tro/shared/widgets/figma_checkbox_tile.dart';
import 'package:khao_sat_nha_tro/shared/widgets/figma_input.dart';
import 'package:khao_sat_nha_tro/shared/widgets/figma_radio_group.dart';
import 'package:khao_sat_nha_tro/shared/widgets/figma_step_header.dart';

/// Bước 3 / 3 — Tiện nghi & Đánh giá (100% tích chọn ô tròn + Skip Logic)
class Step3AmenitiesSection extends GetView<QuestionController> {
  const Step3AmenitiesSection({super.key});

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
                    currentStep: 3,
                    title: 'Tiện nghi',
                    subtitle: 'Chọn tất cả tiện nghi hiện có.',
                    onBack: controller.prevStep,
                    onSaveDraft: controller.saveDraftAndShowScreen,
                  ),
                  const SizedBox(height: 22),

                  FigmaCheckboxTile(
                    label: 'Nhà vệ sinh riêng',
                    value: controller.coVeSinhRieng.value,
                    onChanged: (v) => controller.coVeSinhRieng.value = v,
                  ),
                  const SizedBox(height: 10),

                  FigmaCheckboxTile(
                    label: 'Chỗ để xe',
                    value: controller.coBaiGiuXe.value,
                    onChanged: controller.toggleBaiGiuXe,
                  ),
                  // Skip Logic dạng ô tròn: chỉ hiện khi bật Chỗ để xe
                  if (controller.coBaiGiuXe.value) ...[
                    const SizedBox(height: 10),
                    Container(
                      margin: const EdgeInsets.only(left: 12),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.borderCard),
                      ),
                      child: FigmaRadioGroup<int>(
                        title: 'Phí gửi xe mỗi tháng',
                        columns: 2,
                        value: controller.phiGuiXe.value,
                        options: const [
                          FigmaChoiceOption(value: 0, label: 'Miễn phí'),
                          FigmaChoiceOption(value: 100000, label: '50k – 100k'),
                          FigmaChoiceOption(value: 150000, label: '100k – 150k'),
                          FigmaChoiceOption(value: 200000, label: 'Trên 150k'),
                        ],
                        onChanged: (v) => controller.phiGuiXe.value = v,
                      ),
                    ),
                  ],
                  const SizedBox(height: 10),

                  FigmaCheckboxTile(
                    label: 'Wi-Fi',
                    value: controller.coWifi.value,
                    onChanged: controller.toggleWifi,
                  ),
                  if (controller.coWifi.value) ...[
                    const SizedBox(height: 10),
                    Container(
                      margin: const EdgeInsets.only(left: 12),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.borderCard),
                      ),
                      child: FigmaRadioGroup<int>(
                        title: 'Phí Wi-Fi mỗi tháng',
                        columns: 1,
                        value: controller.phiWifi.value,
                        options: const [
                          FigmaChoiceOption(value: 0, label: 'Miễn phí'),
                          FigmaChoiceOption(value: 50000, label: '50.000 – 80.000đ'),
                          FigmaChoiceOption(value: 100000, label: 'Từ 100.000đ trở lên'),
                        ],
                        onChanged: (v) => controller.phiWifi.value = v,
                      ),
                    ),
                  ],
                  const SizedBox(height: 10),

                  FigmaCheckboxTile(
                    label: 'Máy lạnh',
                    value: controller.coMayLanh.value,
                    onChanged: (v) => controller.coMayLanh.value = v,
                  ),
                  const SizedBox(height: 10),

                  FigmaCheckboxTile(
                    label: 'Bếp riêng',
                    value: controller.coBepRieng.value,
                    onChanged: (v) => controller.coBepRieng.value = v,
                  ),
                  const SizedBox(height: 10),

                  FigmaCheckboxTile(
                    label: 'Bình chữa cháy PCCC',
                    value: controller.coPccc.value,
                    onChanged: (v) => controller.coPccc.value = v,
                  ),
                  const SizedBox(height: 10),

                  FigmaCheckboxTile(
                    label: 'Camera an ninh',
                    value: controller.coCamera.value,
                    onChanged: (v) => controller.coCamera.value = v,
                  ),

                  const SizedBox(height: 24),

                  // Đánh giá An ninh & Vệ sinh dạng tích chọn ô tròn
                  FigmaRadioGroup<int>(
                    title: 'Mức độ an ninh khu vực',
                    columns: 2,
                    value: controller.mucDoAnNinh.value,
                    options: const [
                      FigmaChoiceOption(value: 5, label: 'Rất tốt (5★)'),
                      FigmaChoiceOption(value: 4, label: 'Tốt (4★)'),
                      FigmaChoiceOption(value: 3, label: 'Bình thường (3★)'),
                      FigmaChoiceOption(value: 2, label: 'Cần cải thiện'),
                    ],
                    onChanged: (v) => controller.mucDoAnNinh.value = v,
                  ),

                  const SizedBox(height: 20),

                  FigmaRadioGroup<int>(
                    title: 'Đánh giá vệ sinh chung',
                    columns: 2,
                    value: controller.danhGiaVeSinh.value,
                    options: const [
                      FigmaChoiceOption(value: 5, label: 'Rất sạch (5★)'),
                      FigmaChoiceOption(value: 4, label: 'Sạch sẽ (4★)'),
                      FigmaChoiceOption(value: 3, label: 'Bình thường (3★)'),
                      FigmaChoiceOption(value: 2, label: 'Chưa tốt'),
                    ],
                    onChanged: (v) => controller.danhGiaVeSinh.value = v,
                  ),

                  const SizedBox(height: 20),
                  FigmaInput(
                    label: 'Ghi chú thêm (không bắt buộc)',
                    controller: controller.ghiChuCtrl,
                    hintText: 'Nhập ghi chú thực địa nếu cần...',
                    maxLines: 2,
                  ),
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(22, 8, 22, 16),
          child: FigmaButton(
            label: 'Kiểm tra phiếu   →',
            height: 60,
            onPressed: controller.nextStep,
          ),
        ),
      ],
    );
  }
}
