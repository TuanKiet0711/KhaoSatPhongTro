import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:khao_sat_nha_tro/modules/base/base_view.dart';
import 'package:khao_sat_nha_tro/modules/send_data/send_data_controller.dart';
import 'package:khao_sat_nha_tro/shared/constants/app_colors.dart';
import 'package:khao_sat_nha_tro/shared/utils/validator.dart';
import 'package:khao_sat_nha_tro/shared/widgets/figma_button.dart';

class SendDataScreen extends GetView<SendDataController> {
  const SendDataScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BaseView(
      hasWrapper: true,
      appBarTitle: 'Đồng bộ dữ liệu lên máy chủ',
      onRefresh: controller.loadPending,
      child: Obx(
        () => Column(
          children: [
            Expanded(
              child: controller.pendingList.isEmpty
                  ? ListView(
                      padding: const EdgeInsets.all(22),
                      children: [
                        const SizedBox(height: 60),
                        Center(
                          child: Container(
                            width: 100,
                            height: 100,
                            decoration: const BoxDecoration(
                              color: AppColors.primaryLight,
                              shape: BoxShape.circle,
                            ),
                            alignment: Alignment.center,
                            child: const Text(
                              '✓',
                              style: TextStyle(
                                fontSize: 52,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        const Text(
                          'Tất cả phiếu đã được đồng bộ!',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Không còn phiếu hoàn thành nào đang chờ gửi lên máy chủ.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 16,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(22),
                      itemCount: controller.pendingList.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (_, index) {
                        final item = controller.pendingList[index];
                        return Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.borderCard),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.tenNhaTro,
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      item.diaChi ?? '',
                                      style: const TextStyle(
                                        fontSize: 15,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Lưu lúc: ${AppValidator.formatDateTimeShort(item.ngayCapNhat)}',
                                      style: const TextStyle(
                                        fontSize: 13,
                                        color: AppColors.warning,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              ElevatedButton(
                                onPressed: () => controller.syncSingle(item),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primaryLight,
                                  foregroundColor: AppColors.primary,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: const Text(
                                  'Gửi',
                                  style: TextStyle(fontWeight: FontWeight.w700),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
            if (controller.pendingList.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 8, 22, 16),
                child: FigmaButton(
                  label: 'Đồng bộ tất cả (${controller.pendingList.length} phiếu)',
                  height: 58,
                  onPressed: controller.syncAll,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
