import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:khao_sat_nha_tro/modules/base/base_view.dart';
import 'package:khao_sat_nha_tro/modules/drafts/drafts_controller.dart';
import 'package:khao_sat_nha_tro/shared/constants/app_colors.dart';
import 'package:khao_sat_nha_tro/shared/utils/validator.dart';
import 'package:khao_sat_nha_tro/shared/widgets/figma_button.dart';
import 'package:khao_sat_nha_tro/shared/widgets/figma_confirm_dialog.dart';
import 'package:khao_sat_nha_tro/shared/widgets/figma_date_filter_bar.dart';
import 'package:khao_sat_nha_tro/shared/widgets/figma_pagination_bar.dart';
import 'package:khao_sat_nha_tro/shared/widgets/survey_group_helper.dart';

/// Khớp Figma Screen 8 • Bản nháp + tìm theo ngày + phân trang gọn
class DraftsScreen extends GetView<DraftsController> {
  const DraftsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BaseView(
      onRefresh: controller.loadDrafts,
      child: Obx(
        () => Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(22, 24, 22, 16),
                children: [
                  const Text(
                    'Bản nháp',
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${controller.filteredDrafts.length} phiếu đang làm dở',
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
                            Icons.edit_note_rounded,
                            size: 46,
                            color: AppColors.primary,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            controller.selectedDate.value == null
                                ? 'Không có bản nháp nào đang làm dở'
                                : 'Không có bản nháp trong ngày đã chọn',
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
                                  final stepText = item.buocHienTai >= 4
                                      ? 'Kiểm tra phiếu   →'
                                      : 'Làm tiếp bước ${item.buocHienTai.clamp(1, 3)}   →';
                                  return Container(
                                    margin: const EdgeInsets.only(bottom: 14),
                                    padding: const EdgeInsets.all(18),
                                    decoration: BoxDecoration(
                                      color: AppColors.surface,
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(
                                        color: AppColors.borderCard,
                                      ),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    item.tenNhaTro,
                                                    style: const TextStyle(
                                                      fontSize: 20,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color:
                                                          AppColors.textPrimary,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 4),
                                                  Text(
                                                    item.diaChi?.isNotEmpty ==
                                                            true
                                                        ? item.diaChi!
                                                        : 'Chưa có địa chỉ',
                                                    style: const TextStyle(
                                                      fontSize: 16,
                                                      color: AppColors
                                                          .textSecondary,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 4),
                                                  Text(
                                                    AppValidator
                                                        .formatDateTimeShort(
                                                      item.ngayCapNhat,
                                                    ),
                                                    style: const TextStyle(
                                                      fontSize: 13,
                                                      color: AppColors
                                                          .textSecondary,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            IconButton(
                                              onPressed: () => _confirmDelete(
                                                item.tenNhaTro,
                                                () => controller
                                                    .deleteDraft(item),
                                              ),
                                              icon: const Icon(
                                                Icons.delete_outline,
                                                color: AppColors.textSecondary,
                                              ),
                                              tooltip: 'Xóa bản nháp',
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 16),
                                        FigmaButton(
                                          label: stepText,
                                          height: 54,
                                          borderRadius: 14,
                                          onPressed: () =>
                                              controller.resumeDraft(item),
                                        ),
                                      ],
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
                      totalItems: controller.filteredDrafts.length,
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

  void _confirmDelete(String name, VoidCallback onConfirm) {
    FigmaConfirmDialog.show(
      title: 'Xóa bản nháp?',
      message:
          'Bạn có chắc muốn xóa bản nháp "$name"? Thao tác này không thể hoàn tác.',
      cancelLabel: 'Hủy',
      confirmLabel: 'Xóa',
      isDestructive: true,
      icon: Icons.delete_outline_rounded,
      onConfirm: onConfirm,
    );
  }
}
