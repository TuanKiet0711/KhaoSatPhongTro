import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:khao_sat_nha_tro/models/table/nha_tro_table.dart';
import 'package:khao_sat_nha_tro/modules/base/base_view.dart';
import 'package:khao_sat_nha_tro/modules/home/home_controller.dart';
import 'package:khao_sat_nha_tro/shared/constants/app_colors.dart';
import 'package:khao_sat_nha_tro/shared/constants/storage_constants.dart';
import 'package:khao_sat_nha_tro/shared/utils/validator.dart';
import 'package:khao_sat_nha_tro/shared/widgets/figma_button.dart';

class HomeScreen extends GetView<HomeController> {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BaseView(
      useSafeArea: false,
      onRefresh: controller.refreshHome,
      child: Obx(
        () => ListView(
          padding: EdgeInsets.zero,
          children: [
            // Hero Banner (khớp Figma 1 • Trang chủ) + nút "+ Tạo phiếu khảo sát"
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: double.infinity,
                  color: AppColors.primaryLight,
                  padding: EdgeInsets.only(
                    top: MediaQuery.of(context).padding.top + 16,
                    left: 22,
                    right: 22,
                    bottom: 54,
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          _HeaderActionPill(
                            icon: Icons.map_outlined,
                            label: 'Khu vực',
                            onTap: controller.openKhuVuc,
                          ),
                          const SizedBox(width: 8),
                          _HeaderActionPill(
                            icon: controller.isDownloading.value
                                ? Icons.sync_rounded
                                : Icons.refresh_rounded,
                            label: controller.isDownloading.value
                                ? 'Đang tải...'
                                : 'Làm mới',
                            onTap: controller.syncFromServer,
                          ),
                          const SizedBox(width: 8),
                          _HeaderIconButton(
                            icon: Icons.settings_outlined,
                            tooltip: 'Cài đặt',
                            onTap: controller.openSettings,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Khảo sát',
                                  style: TextStyle(
                                    fontSize: 31,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.primary,
                                    height: 1.15,
                                  ),
                                ),
                                SizedBox(height: 2),
                                Text(
                                  'nhà trọ\nsinh viên',
                                  style: TextStyle(
                                    fontSize: 35,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                    height: 1.12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(
                            width: 148,
                            height: 136,
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                Positioned(
                                  right: 10,
                                  top: 0,
                                  child: Container(
                                    width: 70,
                                    height: 70,
                                    decoration: const BoxDecoration(
                                      color: AppColors.accentSun,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                ),
                                Positioned(
                                  right: 0,
                                  bottom: 0,
                                  child: SvgPicture.asset(
                                    AppAssets.heroHouse,
                                    width: 145,
                                    height: 125,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                Positioned(
                  left: 22,
                  right: 22,
                  bottom: -30,
                  child: FigmaButton(
                    label: '+   Tạo phiếu khảo sát',
                    height: 62,
                    borderRadius: 16,
                    onPressed: controller.createNewSurvey,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 50),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (controller.pendingSyncCount.value > 0) ...[
                    InkWell(
                      onTap: controller.openSendData,
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.warningSoft,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: AppColors.warning.withValues(alpha: 0.4),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.cloud_upload_outlined,
                              color: AppColors.warning,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                '${controller.pendingSyncCount.value} phiếu chờ đồng bộ lên máy chủ',
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                            const Text(
                              'Đồng bộ →',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: AppColors.warning,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                  ],

                  // Mục "Đang làm dở" — rút gọn tối đa 2 phiếu mới nhất + nút Xem tất cả
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Đang làm dở',
                        style: TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      if (controller.drafts.length > HomeController.maxHomeDrafts)
                        InkWell(
                          onTap: () => controller.goToTab(1),
                          borderRadius: BorderRadius.circular(8),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 4,
                            ),
                            child: Text(
                              'Xem tất cả (${controller.drafts.length}) →',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        )
                      else
                        InkWell(
                          onTap: controller.showProgressChart.toggle,
                          borderRadius: BorderRadius.circular(10),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.pie_chart_outline,
                                  size: 18,
                                  color: AppColors.primary,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  controller.showProgressChart.value
                                      ? 'Ẩn tiến độ'
                                      : 'Tiến độ (${controller.completedCount}/${controller.totalCount})',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),

                  if (controller.showProgressChart.value) ...[
                    const SizedBox(height: 12),
                    _ProgressChartCard(controller: controller),
                  ],

                  const SizedBox(height: 12),
                  if (controller.previewDrafts.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppColors.borderCard),
                      ),
                      child: const Text(
                        'Chưa có phiếu nào đang làm dở.',
                        style: TextStyle(
                          fontSize: 15,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    )
                  else
                    ...controller.previewDrafts.map(
                      (item) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _HomeDraftCard(
                          item: item,
                          areaName: controller.areaLabel(item.maKhuVuc),
                          onContinue: () => controller.resumeDraft(item),
                        ),
                      ),
                    ),

                  const SizedBox(height: 16),

                  // Mục "Đã gửi gần đây" — rút gọn tối đa 3 phiếu mới nhất + nút Xem tất cả
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Đã gửi gần đây',
                        style: TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      if (controller.recentSent.length >
                          HomeController.maxHomeRecentSent)
                        InkWell(
                          onTap: () => controller.goToTab(2),
                          borderRadius: BorderRadius.circular(8),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 4,
                            ),
                            child: Text(
                              'Xem tất cả (${controller.recentSent.length}) →',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  if (controller.previewRecentSent.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Text(
                        'Chưa có phiếu nào hoàn thành.',
                        style: TextStyle(
                          fontSize: 15,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    )
                  else
                    ...controller.previewRecentSent.map(
                      (item) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _HomeSentTile(
                          item: item,
                          areaName: controller.areaLabel(item.maKhuVuc),
                          onTap: () => controller.openReviewSurvey(item),
                        ),
                      ),
                    ),

                  const SizedBox(height: 24),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeaderActionPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _HeaderActionPill({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.surface.withValues(alpha: 0.78),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: AppColors.primary),
            const SizedBox(width: 4),
            Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  const _HeaderIconButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(7),
          decoration: BoxDecoration(
            color: AppColors.surface.withValues(alpha: 0.78),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 18, color: AppColors.primary),
        ),
      ),
    );
  }
}

class _HomeDraftCard extends StatelessWidget {
  final NhaTroTable item;
  final String areaName;
  final VoidCallback onContinue;

  const _HomeDraftCard({
    required this.item,
    required this.areaName,
    required this.onContinue,
  });

  @override
  Widget build(BuildContext context) {
    final stepText = item.buocHienTai >= 4
        ? 'Kiểm tra phiếu   →'
        : 'Làm tiếp bước ${item.buocHienTai.clamp(1, 3)}   →';

    return InkWell(
      onTap: onContinue,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.borderCard, width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    item.tenNhaTro,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    areaName,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 5),
            Text(
              item.diaChi?.isNotEmpty == true
                  ? item.diaChi!
                  : 'Chưa có địa chỉ cụ thể',
              style: const TextStyle(
                fontSize: 16,
                color: AppColors.textSecondary,
              ),
            ),
            if ((item.ngayCapNhat ?? '').isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                AppValidator.formatDateTimeShort(item.ngayCapNhat),
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
            const SizedBox(height: 16),
            FigmaButton(
              label: stepText,
              variant: FigmaButtonVariant.softMint,
              height: 54,
              borderRadius: 14,
              onPressed: onContinue,
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeSentTile extends StatelessWidget {
  final NhaTroTable item;
  final String areaName;
  final VoidCallback onTap;

  const _HomeSentTile({
    required this.item,
    required this.areaName,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isSynced = item.isSync == 1;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.borderCard.withValues(alpha: 0.6)),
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
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$areaName  •  ${AppValidator.formatDateTimeShort(item.ngayCapNhat)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              isSynced ? '✓  Đã gửi' : '◷  Chờ đồng bộ',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: isSynced ? AppColors.primary : AppColors.warning,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProgressChartCard extends StatelessWidget {
  final HomeController controller;

  const _ProgressChartCard({required this.controller});

  @override
  Widget build(BuildContext context) {
    final completed = controller.completedCount.toDouble();
    final draft = controller.inProgressCount.toDouble();
    final pending = controller.pendingCount.toDouble();
    final total = completed + draft + pending;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderCard),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 110,
            height: 110,
            child: PieChart(
              PieChartData(
                sectionsSpace: 2,
                centerSpaceRadius: 26,
                sections: total == 0
                    ? [
                        PieChartSectionData(
                          value: 1,
                          color: AppColors.progressInactive,
                          radius: 20,
                          showTitle: false,
                        ),
                      ]
                    : [
                        PieChartSectionData(
                          value: completed,
                          color: AppColors.primary,
                          radius: 22,
                          showTitle: false,
                        ),
                        PieChartSectionData(
                          value: draft,
                          color: AppColors.accentSun,
                          radius: 22,
                          showTitle: false,
                        ),
                        PieChartSectionData(
                          value: pending,
                          color: AppColors.progressInactive,
                          radius: 22,
                          showTitle: false,
                        ),
                      ],
              ),
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Tiến độ khảo sát',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                _LegendRow(
                  color: AppColors.primary,
                  label: 'Hoàn thành: ${controller.completedCount}',
                ),
                const SizedBox(height: 4),
                _LegendRow(
                  color: AppColors.accentSun,
                  label: 'Đang làm dở: ${controller.inProgressCount}',
                ),
                const SizedBox(height: 4),
                _LegendRow(
                  color: AppColors.progressInactive,
                  label: 'Chưa khảo sát: ${controller.pendingCount}',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendRow extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendRow({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(fontSize: 14, color: AppColors.textSecondary),
        ),
      ],
    );
  }
}
