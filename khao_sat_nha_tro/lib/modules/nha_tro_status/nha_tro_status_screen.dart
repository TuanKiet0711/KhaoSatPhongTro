import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:khao_sat_nha_tro/modules/base/base_view.dart';
import 'package:khao_sat_nha_tro/modules/nha_tro_status/nha_tro_status_controller.dart';
import 'package:khao_sat_nha_tro/shared/constants/app_colors.dart';
import 'package:khao_sat_nha_tro/shared/constants/enums.dart';
import 'package:khao_sat_nha_tro/shared/widgets/figma_button.dart';
import 'package:khao_sat_nha_tro/shared/widgets/figma_input.dart';

class NhaTroStatusScreen extends GetView<NhaTroStatusController> {
  const NhaTroStatusScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BaseView(
      hasWrapper: true,
      appBarTitle: 'Xác nhận trạng thái nhà trọ',
      child: Obx(() {
        final item = controller.nhaTro.value;
        if (item == null) {
          return const Center(child: CircularProgressIndicator());
        }

        return Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: AppColors.primaryLight,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.tenNhaTro,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${item.diaChi ?? ''}${item.phuongXa != null ? ', ${item.phuongXa}' : ''}',
                            style: const TextStyle(
                              fontSize: 16,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),

                    const Text(
                      'Trạng thái tiếp cận',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),

                    ...[
                      TrangThaiKhaoSat.dangKhaoSat,
                      TrangThaiKhaoSat.hoanThanh,
                      TrangThaiKhaoSat.dongCuaVangChu,
                    ].map((st) {
                      final selected = controller.selectedStatus.value == st;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: InkWell(
                          onTap: () => controller.selectedStatus.value = st,
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 16,
                            ),
                            decoration: BoxDecoration(
                              color: selected
                                  ? AppColors.primaryLight
                                  : AppColors.surface,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: selected
                                    ? AppColors.primary
                                    : AppColors.borderCard,
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  selected
                                      ? Icons.radio_button_checked_rounded
                                      : Icons.radio_button_off_rounded,
                                  color: AppColors.primary,
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  TrangThaiKhaoSat.label(st),
                                  style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),

                    const SizedBox(height: 18),
                    FigmaInput(
                      label: 'Ghi chú thực địa',
                      controller: controller.ghiChuCtrl,
                      hintText: 'VD: Chủ trọ hẹn chiều quay lại...',
                      maxLines: 2,
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 8, 22, 16),
              child: FigmaButton(
                label: controller.selectedStatus.value ==
                        TrangThaiKhaoSat.dongCuaVangChu
                    ? 'Lưu trạng thái vắng chủ'
                    : 'Bắt đầu / Tiếp tục phỏng vấn   →',
                height: 58,
                onPressed: controller.saveAndProceed,
              ),
            ),
          ],
        );
      }),
    );
  }
}
