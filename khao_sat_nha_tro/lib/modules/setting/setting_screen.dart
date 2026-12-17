import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:khao_sat_nha_tro/modules/base/base_view.dart';
import 'package:khao_sat_nha_tro/modules/setting/setting_controller.dart';
import 'package:khao_sat_nha_tro/shared/constants/app_colors.dart';
import 'package:khao_sat_nha_tro/shared/widgets/figma_button.dart';

class SettingScreen extends GetView<SettingController> {
  const SettingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BaseView(
      hasWrapper: true,
      appBarTitle: 'Cài đặt & Tài khoản',
      child: Obx(
        () => ListView(
          padding: const EdgeInsets.all(22),
          children: [
            // Thông tin CTV
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      controller.currentMaCtv.isNotEmpty
                          ? controller.currentMaCtv.substring(0, 1).toUpperCase()
                          : 'C',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          controller.currentHoTen.isEmpty
                              ? 'Cộng tác viên'
                              : controller.currentHoTen,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Mã cộng tác viên: ${controller.currentMaCtv}',
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Thống kê dữ liệu cục bộ
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.borderCard),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _StatTile(
                      label: 'Nhà trọ trên máy',
                      value: '${controller.totalLocalHouses.value}',
                    ),
                  ),
                  Container(width: 1, height: 40, color: AppColors.divider),
                  Expanded(
                    child: _StatTile(
                      label: 'Chờ đồng bộ',
                      value: '${controller.pendingSyncCount.value}',
                      highlightWarning: controller.pendingSyncCount.value > 0,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 28),
            FigmaButton(
              label: 'Xóa dữ liệu ngoại tuyến trên máy',
              variant: FigmaButtonVariant.outlined,
              height: 54,
              onPressed: controller.clearLocalDatabase,
            ),
            const SizedBox(height: 14),
            FigmaButton(
              label: 'Đăng xuất',
              height: 54,
              onPressed: controller.logout,
            ),
          ],
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final String label;
  final String value;
  final bool highlightWarning;

  const _StatTile({
    required this.label,
    required this.value,
    this.highlightWarning = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: highlightWarning ? AppColors.warning : AppColors.primary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 14, color: AppColors.textSecondary),
        ),
      ],
    );
  }
}
