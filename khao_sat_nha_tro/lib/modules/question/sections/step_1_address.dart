import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:khao_sat_nha_tro/modules/question/question_controller.dart';
import 'package:khao_sat_nha_tro/shared/constants/app_colors.dart';
import 'package:khao_sat_nha_tro/shared/constants/enums.dart';
import 'package:khao_sat_nha_tro/shared/widgets/figma_button.dart';
import 'package:khao_sat_nha_tro/shared/widgets/figma_input.dart';
import 'package:khao_sat_nha_tro/shared/widgets/figma_radio_group.dart';
import 'package:khao_sat_nha_tro/shared/widgets/figma_step_header.dart';

/// Bước 1 / 3 — Thông tin & Vị trí nhà trọ (chọn nhanh bằng ô tròn)
class Step1AddressSection extends GetView<QuestionController> {
  const Step1AddressSection({super.key});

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
                    currentStep: 1,
                    title: 'Địa chỉ nhà trọ',
                    subtitle: 'Điền tên nhà trọ và tích chọn thông tin bên dưới.',
                    onBack: controller.prevStep,
                    onSaveDraft: controller.saveDraftAndShowScreen,
                  ),
                  const SizedBox(height: 22),

                  FigmaInput(
                    label: 'Tên nhà trọ',
                    controller: controller.tenNhaTroCtrl,
                    hintText: 'VD: Nhà trọ An Bình',
                    onChanged: controller.clearStepError,
                  ),
                  const SizedBox(height: 16),

                  FigmaInput(
                    label: 'Số nhà và tên đường',
                    controller: controller.diaChiCtrl,
                    hintText: 'VD: 25 Nguyễn Văn Lượng',
                    onChanged: controller.clearStepError,
                  ),
                  const SizedBox(height: 22),

                  // Tích chọn ô tròn Khu vực / Phường xã
                  if (controller.khuVucList.isNotEmpty) ...[
                    FigmaRadioGroup<String>(
                      title: 'Khu vực / Phường xã',
                      columns: 1,
                      value: controller.selectedMaKhuVuc.value,
                      options: controller.khuVucList
                          .map(
                            (kv) => FigmaChoiceOption<String>(
                              value: kv.maKhuVuc,
                              label: kv.tenKhuVuc,
                              subtitle: [kv.quanHuyen, kv.tinhThanh]
                                  .where((s) => s != null && s.isNotEmpty)
                                  .join(', '),
                            ),
                          )
                          .toList(),
                      onChanged: controller.selectKhuVuc,
                    ),
                    const SizedBox(height: 22),
                  ],

                  // Tích chọn ô tròn Loại hình nhà trọ
                  FigmaRadioGroup<int>(
                    title: 'Loại hình nhà trọ',
                    columns: 1,
                    value: controller.loaiHinh.value,
                    options: const [
                      FigmaChoiceOption(
                        value: LoaiHinhNhaTro.dayTro,
                        label: 'Dãy trọ sinh viên',
                        subtitle: 'Các phòng độc lập nối liền nhau',
                      ),
                      FigmaChoiceOption(
                        value: LoaiHinhNhaTro.chungCuMini,
                        label: 'Chung cư mini / Căn hộ dịch vụ',
                        subtitle: 'Nhà nhiều tầng, khép kín',
                      ),
                      FigmaChoiceOption(
                        value: LoaiHinhNhaTro.oChungChu,
                        label: 'Ở chung chủ',
                        subtitle: 'Thuê phòng trong nhà chủ trọ',
                      ),
                    ],
                    onChanged: (v) => controller.loaiHinh.value = v,
                  ),
                  const SizedBox(height: 22),

                  // Tích chọn ô tròn Quy mô (Tổng số phòng)
                  FigmaRadioGroup<int>(
                    title: 'Quy mô nhà trọ',
                    columns: 2,
                    value: controller.tongSoPhong.value,
                    options: const [
                      FigmaChoiceOption(value: 8, label: 'Dưới 10 phòng'),
                      FigmaChoiceOption(value: 15, label: '10 – 20 phòng'),
                      FigmaChoiceOption(value: 30, label: '21 – 40 phòng'),
                      FigmaChoiceOption(value: 50, label: 'Trên 40 phòng'),
                    ],
                    onChanged: (v) => controller.tongSoPhong.value = v,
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
