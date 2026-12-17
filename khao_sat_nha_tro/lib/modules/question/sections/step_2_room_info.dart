import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:khao_sat_nha_tro/modules/question/question_controller.dart';
import 'package:khao_sat_nha_tro/shared/constants/app_colors.dart';
import 'package:khao_sat_nha_tro/shared/utils/validator.dart';
import 'package:khao_sat_nha_tro/shared/widgets/figma_button.dart';
import 'package:khao_sat_nha_tro/shared/widgets/figma_input.dart';
import 'package:khao_sat_nha_tro/shared/widgets/figma_radio_group.dart';
import 'package:khao_sat_nha_tro/shared/widgets/figma_step_header.dart';

/// Bước 2 / 3 — Thông tin phòng & Chi phí (100% trắc nghiệm tích chọn ô tròn)
class Step2RoomInfoSection extends GetView<QuestionController> {
  const Step2RoomInfoSection({super.key});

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
                    currentStep: 2,
                    title: 'Thông tin phòng',
                    subtitle: 'Chạm chọn mức phù hợp cho từng mục.',
                    onBack: controller.prevStep,
                    onSaveDraft: controller.saveDraftAndShowScreen,
                  ),
                  const SizedBox(height: 22),

                  // 1. Giá thuê mỗi tháng
                  FigmaRadioGroup<int>(
                    title: 'Giá thuê mỗi tháng',
                    columns: 2,
                    value: controller.useCustomPrice.value
                        ? -1
                        : controller.giaThueThang.value,
                    options: const [
                      FigmaChoiceOption(value: 1800000, label: 'Dưới 2 triệu'),
                      FigmaChoiceOption(value: 2500000, label: '2 – 3 triệu'),
                      FigmaChoiceOption(value: 3500000, label: '3 – 4 triệu'),
                      FigmaChoiceOption(value: 4500000, label: 'Trên 4 triệu'),
                    ],
                    onChanged: (v) {
                      controller.useCustomPrice.value = false;
                      controller.giaThueThang.value = v;
                      controller.clearStepError();
                    },
                  ),
                  const SizedBox(height: 8),
                  FigmaRadioTile(
                    label: 'Nhập mức giá cụ thể khác',
                    compact: true,
                    selected: controller.useCustomPrice.value,
                    onTap: () {
                      controller.useCustomPrice.toggle();
                      controller.clearStepError();
                    },
                  ),
                  if (controller.useCustomPrice.value) ...[
                    const SizedBox(height: 10),
                    FigmaInput(
                      label: 'Giá thuê cụ thể',
                      controller: controller.giaThueCustomCtrl,
                      hintText: 'VD: 2.750.000',
                      suffixUnit: 'đồng',
                      keyboardType: TextInputType.number,
                      inputFormatters: [ThousandsSeparatorInputFormatter()],
                      onChanged: controller.clearStepError,
                    ),
                  ],

                  const SizedBox(height: 22),

                  // 2. Diện tích phòng
                  FigmaRadioGroup<double>(
                    title: 'Diện tích phòng phổ biến',
                    columns: 2,
                    value: controller.dienTich.value,
                    options: const [
                      FigmaChoiceOption(value: 12, label: 'Dưới 15 m²'),
                      FigmaChoiceOption(value: 20, label: '15 – 20 m²'),
                      FigmaChoiceOption(value: 24, label: '20 – 25 m²'),
                      FigmaChoiceOption(value: 30, label: 'Trên 25 m²'),
                    ],
                    onChanged: (v) => controller.dienTich.value = v,
                  ),

                  const SizedBox(height: 22),

                  // 3. Số người tối đa mỗi phòng
                  FigmaRadioGroup<int>(
                    title: 'Số người tối đa mỗi phòng',
                    columns: 2,
                    value: controller.soNguoiToiDa.value,
                    options: const [
                      FigmaChoiceOption(value: 2, label: '1 – 2 người'),
                      FigmaChoiceOption(value: 3, label: '3 người'),
                      FigmaChoiceOption(value: 4, label: '4 người'),
                      FigmaChoiceOption(value: 5, label: '5+ người'),
                    ],
                    onChanged: (v) => controller.soNguoiToiDa.value = v,
                  ),

                  const SizedBox(height: 22),

                  // 4. Tình trạng phòng trống
                  FigmaRadioGroup<int>(
                    title: 'Số phòng còn trống',
                    columns: 2,
                    value: controller.soPhongTrong.value,
                    options: const [
                      FigmaChoiceOption(value: 0, label: 'Hết phòng'),
                      FigmaChoiceOption(value: 2, label: '1 – 2 phòng'),
                      FigmaChoiceOption(value: 4, label: '3 – 5 phòng'),
                      FigmaChoiceOption(value: 6, label: 'Trên 5 phòng'),
                    ],
                    onChanged: (v) => controller.soPhongTrong.value = v,
                  ),

                  const SizedBox(height: 22),

                  // 5. Giá điện (có cảnh báo bất thường > 5.000đ)
                  FigmaRadioGroup<int>(
                    title: 'Giá điện',
                    helperText: controller.giaDienWarning,
                    columns: 2,
                    value: controller.giaDien.value,
                    options: const [
                      FigmaChoiceOption(value: 2500, label: 'Giá nhà nước'),
                      FigmaChoiceOption(value: 3500, label: '3.000 – 3.500đ'),
                      FigmaChoiceOption(value: 4000, label: '3.800 – 4.000đ'),
                      FigmaChoiceOption(value: 5200, label: 'Trên 4.500đ'),
                    ],
                    onChanged: (v) => controller.giaDien.value = v,
                  ),

                  const SizedBox(height: 22),

                  // 6. Giá nước
                  FigmaRadioGroup<int>(
                    title: 'Giá nước',
                    columns: 2,
                    value: controller.giaNuoc.value,
                    options: const [
                      FigmaChoiceOption(value: 0, label: 'Miễn phí'),
                      FigmaChoiceOption(value: 18000, label: '15–20k / m³'),
                      FigmaChoiceOption(value: 80000, label: '50–100k / người'),
                      FigmaChoiceOption(value: 120000, label: 'Trên 100k'),
                    ],
                    onChanged: (v) => controller.giaNuoc.value = v,
                  ),

                  const SizedBox(height: 22),

                  // 7. Tiền đặt cọc
                  FigmaRadioGroup<int>(
                    title: 'Yêu cầu đặt cọc',
                    columns: 1,
                    value: controller.tienCocThang.value,
                    options: const [
                      FigmaChoiceOption(value: 0, label: 'Không cần đặt cọc'),
                      FigmaChoiceOption(value: 1, label: 'Đặt cọc 1 tháng'),
                      FigmaChoiceOption(value: 2, label: 'Đặt cọc 2 tháng'),
                    ],
                    onChanged: (v) => controller.tienCocThang.value = v,
                  ),
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(22, 8, 22, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Obx(() {
                final err = controller.stepError.value;
                if (err.isEmpty) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.error_outline_rounded,
                        size: 18,
                        color: AppColors.error,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          err,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: AppColors.error,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
              FigmaButton(
                label: 'Tiếp tục   →',
                height: 60,
                onPressed: controller.nextStep,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
