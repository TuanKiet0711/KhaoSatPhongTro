import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:khao_sat_nha_tro/modules/base/base_view.dart';
import 'package:khao_sat_nha_tro/modules/nha_tro/nha_tro_controller.dart';
import 'package:khao_sat_nha_tro/shared/constants/app_colors.dart';
import 'package:khao_sat_nha_tro/shared/constants/enums.dart';
import 'package:khao_sat_nha_tro/shared/utils/validator.dart';
import 'package:khao_sat_nha_tro/shared/widgets/figma_button.dart';
import 'package:khao_sat_nha_tro/shared/widgets/figma_date_filter_bar.dart';
import 'package:khao_sat_nha_tro/shared/widgets/figma_pagination_bar.dart';
import 'package:khao_sat_nha_tro/shared/widgets/survey_group_helper.dart';

class NhaTroScreen extends GetView<NhaTroController> {
  const NhaTroScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BaseView(
      hasWrapper: true,
      appBarTitle: controller.tenKhuVuc,
      onRefresh: controller.loadNhaTros,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 8, 22, 10),
            child: TextField(
              controller: controller.searchCtrl,
              onChanged: controller.setSearch,
              decoration: const InputDecoration(
                hintText: 'Tìm theo tên nhà trọ, địa chỉ...',
                prefixIcon: Icon(Icons.search_rounded, color: AppColors.primary),
              ),
            ),
          ),
          // Thanh tìm theo ngày gọn trong khu vực
          Obx(
            () => FigmaDateFilterBar(
              selectedDate: controller.selectedDate.value,
              padding: const EdgeInsets.symmetric(horizontal: 22),
              onDateChanged: controller.setDateFilter,
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 42,
            child: Obx(
              () => ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 22),
                children: [
                  _FilterChipItem(
                    label: 'Tất cả',
                    selected: controller.selectedStatus.value == -1,
                    onTap: () => controller.setStatus(-1),
                  ),
                  _FilterChipItem(
                    label: 'Chưa KS',
                    selected: controller.selectedStatus.value == 0,
                    onTap: () => controller.setStatus(0),
                  ),
                  _FilterChipItem(
                    label: 'Đang làm',
                    selected: controller.selectedStatus.value == 1,
                    onTap: () => controller.setStatus(1),
                  ),
                  _FilterChipItem(
                    label: 'Hoàn thành',
                    selected: controller.selectedStatus.value == 2,
                    onTap: () => controller.setStatus(2),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: Obx(() {
              final groups = controller.dateGroups;
              if (groups.isEmpty) {
                return const Center(
                  child: Text(
                    'Không tìm thấy phiếu khảo sát phù hợp.',
                    style:
                        TextStyle(fontSize: 16, color: AppColors.textSecondary),
                  ),
                );
              }
              return ListView(
                padding: const EdgeInsets.fromLTRB(22, 6, 22, 16),
                children: [
                  ...groups.map(
                    (dateGroup) => Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        DateGroupHeader(dateLabel: dateGroup.dateLabel),
                        ...dateGroup.items.map((item) {
                          final isDone = item.isCompleted == 1;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: InkWell(
                              onTap: () => controller.openStatusAndGps(item),
                              borderRadius: BorderRadius.circular(16),
                              child: Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: AppColors.surface,
                                  borderRadius: BorderRadius.circular(16),
                                  border:
                                      Border.all(color: AppColors.borderCard),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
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
                                            item.diaChi ?? 'Chưa có địa chỉ',
                                            style: const TextStyle(
                                              fontSize: 15,
                                              color: AppColors.textSecondary,
                                            ),
                                          ),
                                          if ((item.ngayCapNhat ?? '')
                                              .isNotEmpty) ...[
                                            const SizedBox(height: 4),
                                            Text(
                                              AppValidator.formatDateTimeShort(
                                                item.ngayCapNhat,
                                              ),
                                              style: const TextStyle(
                                                fontSize: 13,
                                                color: AppColors.textSecondary,
                                              ),
                                            ),
                                          ],
                                          const SizedBox(height: 8),
                                          Wrap(
                                            spacing: 8,
                                            runSpacing: 6,
                                            children: [
                                              _StatusBadge(
                                                label: TrangThaiKhaoSat.label(
                                                  item.trangThaiKs,
                                                ),
                                                isDone: isDone,
                                              ),
                                              if (item.isCompleted == 1)
                                                _StatusBadge(
                                                  label: item.isSync == 1
                                                      ? '✓ Đã đồng bộ'
                                                      : 'Chờ đồng bộ',
                                                  isDone: item.isSync == 1,
                                                ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                    const Icon(
                                      Icons.chevron_right_rounded,
                                      color: AppColors.primary,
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
                  FigmaPaginationBar(
                    currentPage: controller.currentPage.value,
                    totalPages: controller.totalPages,
                    totalItems: controller.filteredItems.length,
                    onPrev: controller.prevPage,
                    onNext: controller.nextPage,
                  ),
                ],
              );
            }),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 8, 22, 16),
            child: FigmaButton(
              label: '+   Thêm nhà trọ mới',
              height: 56,
              onPressed: controller.createInThisArea,
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChipItem extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChipItem({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        selectedColor: AppColors.primaryLight,
        backgroundColor: AppColors.surface,
        labelStyle: TextStyle(
          color: selected ? AppColors.primary : AppColors.textSecondary,
          fontWeight: FontWeight.w600,
        ),
        side: BorderSide(
          color: selected ? AppColors.primary : AppColors.borderCard,
        ),
        onSelected: (_) => onTap(),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String label;
  final bool isDone;

  const _StatusBadge({required this.label, required this.isDone});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isDone ? AppColors.primaryLight : AppColors.warningSoft,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: isDone ? AppColors.primary : AppColors.warning,
        ),
      ),
    );
  }
}
