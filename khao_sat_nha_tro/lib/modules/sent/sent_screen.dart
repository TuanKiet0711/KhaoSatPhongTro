import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:khao_sat_nha_tro/modules/base/base_view.dart';
import 'package:khao_sat_nha_tro/modules/sent/sent_controller.dart';
import 'package:khao_sat_nha_tro/shared/constants/app_colors.dart';
import 'package:khao_sat_nha_tro/shared/utils/validator.dart';
import 'package:khao_sat_nha_tro/shared/widgets/figma_button.dart';
import 'package:khao_sat_nha_tro/shared/widgets/figma_date_filter_bar.dart';
import 'package:khao_sat_nha_tro/shared/widgets/figma_pagination_bar.dart';
import 'package:khao_sat_nha_tro/shared/widgets/survey_group_helper.dart';

/// Khớp Figma Screen 9 • Đã gửi + tìm theo ngày + phân trang gọn
class SentScreen extends GetView<SentController> {
  const SentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BaseView(
      onRefresh: controller.loadLocalSent,
      child: Obx(
        () => Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(22, 24, 22, 16),
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const Text(
                        'Đã gửi',
                        style: TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      if (controller.pendingSyncCount > 0)
                        ElevatedButton.icon(
                          onPressed: controller.syncPendingSurveys,
                          icon: const Icon(Icons.sync_rounded, size: 18),
                          label:
                              Text('Đồng bộ (${controller.pendingSyncCount})'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryLight,
                            foregroundColor: AppColors.primary,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${controller.filteredSent.length} phiếu đã hoàn thành',
                    style: const TextStyle(
                      fontSize: 17,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 14),
                  FigmaDateFilterBar(
                    selectedDate: controller.selectedDate.value,
                    onDateChanged: controller.setDateFilter,
                  ),
                  const SizedBox(height: 16),
                  if (controller.areaGroups.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.borderCard),
                      ),
                      child: Column(
                        children: [
                          const Icon(
                            Icons.check_circle_outline_rounded,
                            size: 46,
                            color: AppColors.primary,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            controller.selectedDate.value == null
                                ? 'Chưa có phiếu nào được gửi'
                                : 'Không có phiếu đã gửi trong ngày đã chọn',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    )
                  else ...[
                    ...controller.areaGroups.map(
                      (areaGroup) => Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AreaGroupHeader(
                            tenKhuVuc: areaGroup.tenKhuVuc,
                            count: areaGroup.totalCount,
                          ),
                          ...areaGroup.dateGroups.map(
                            (dateGroup) => Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                DateGroupHeader(dateLabel: dateGroup.dateLabel),
                                ...dateGroup.items.map((item) {
                                  final isSynced = item.isSync == 1;
                                  final dateTimeStr =
                                      AppValidator.formatDateTimeShort(
                                    item.ngayCapNhat,
                                  );
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 12),
                                    child: InkWell(
                                      onTap: () => controller.viewSurvey(item),
                                      borderRadius: BorderRadius.circular(16),
                                      child: Container(
                                        width: double.infinity,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 18,
                                          vertical: 16,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.surface,
                                          borderRadius:
                                              BorderRadius.circular(16),
                                          border: Border.all(
                                            color: isSynced
                                                ? AppColors.borderCard
                                                : AppColors.warning
                                                    .withValues(alpha: 0.45),
                                          ),
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              item.tenNhaTro,
                                              style: const TextStyle(
                                                fontSize: 19,
                                                fontWeight: FontWeight.w700,
                                                color: AppColors.textPrimary,
                                              ),
                                            ),
                                            const SizedBox(height: 8),
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                Expanded(
                                                  child: Text(
                                                    isSynced
                                                        ? '✓  Đã gửi • $dateTimeStr'
                                                        : '◷  Lưu Offline • $dateTimeStr',
                                                    style: TextStyle(
                                                      fontSize: 14,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color: isSynced
                                                          ? AppColors.primary
                                                          : AppColors.warning,
                                                    ),
                                                  ),
                                                ),
                                                const Icon(
                                                  Icons.chevron_right_rounded,
                                                  color:
                                                      AppColors.textSecondary,
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  );
                                }),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    FigmaPaginationBar(
                      currentPage: controller.currentPage.value,
                      totalPages: controller.totalPages,
                      totalItems: controller.filteredSent.length,
                      onPrev: controller.prevPage,
                      onNext: controller.nextPage,
                    ),
                  ],
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 8, 22, 16),
              child: FigmaButton(
                label: '+   Tạo phiếu khảo sát',
                height: 60,
                borderRadius: 16,
                onPressed: controller.createNewSurvey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
