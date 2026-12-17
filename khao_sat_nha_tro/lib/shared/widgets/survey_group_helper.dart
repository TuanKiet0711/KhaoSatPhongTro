import 'package:flutter/material.dart';
import 'package:khao_sat_nha_tro/models/table/nha_tro_table.dart';
import 'package:khao_sat_nha_tro/shared/constants/app_colors.dart';
import 'package:khao_sat_nha_tro/shared/utils/validator.dart';

class DateSurveyGroup {
  final String dateKey;
  final String dateLabel;
  final List<NhaTroTable> items;

  DateSurveyGroup({
    required this.dateKey,
    required this.dateLabel,
    required this.items,
  });
}

class AreaSurveyGroup {
  final String maKhuVuc;
  final String tenKhuVuc;
  final List<DateSurveyGroup> dateGroups;

  AreaSurveyGroup({
    required this.maKhuVuc,
    required this.tenKhuVuc,
    required this.dateGroups,
  });

  int get totalCount =>
      dateGroups.fold(0, (sum, group) => sum + group.items.length);
}

class SurveyGrouping {
  SurveyGrouping._();

  /// Nhóm danh sách phiếu theo từng ngày (mới nhất lên trước)
  static List<DateSurveyGroup> groupByDate(List<NhaTroTable> items) {
    final map = <String, List<NhaTroTable>>{};
    for (final item in items) {
      final key = AppValidator.dateKey(item.ngayCapNhat);
      map.putIfAbsent(key, () => []).add(item);
    }

    final sortedKeys = map.keys.toList()..sort((a, b) => b.compareTo(a));
    return sortedKeys.map((key) {
      final list = map[key]!;
      return DateSurveyGroup(
        dateKey: key,
        dateLabel: AppValidator.formatDateGroupLabel(list.first.ngayCapNhat),
        items: list,
      );
    }).toList();
  }

  /// Nhóm danh sách phiếu theo Khu vực -> bên trong mỗi Khu vực nhóm theo Ngày
  static List<AreaSurveyGroup> groupByAreaThenDate(
    List<NhaTroTable> items,
    Map<String, String> areaNameMap,
  ) {
    final areaMap = <String, List<NhaTroTable>>{};
    for (final item in items) {
      final code = item.maKhuVuc.isEmpty ? 'KHAC' : item.maKhuVuc;
      areaMap.putIfAbsent(code, () => []).add(item);
    }

    final sortedAreas = areaMap.keys.toList()..sort();
    return sortedAreas.map((code) {
      final areaItems = areaMap[code]!;
      final areaName = areaNameMap[code] ?? 'Khu vực $code';
      return AreaSurveyGroup(
        maKhuVuc: code,
        tenKhuVuc: areaName,
        dateGroups: groupByDate(areaItems),
      );
    }).toList();
  }
}

class AreaGroupHeader extends StatelessWidget {
  final String tenKhuVuc;
  final int count;

  const AreaGroupHeader({
    super.key,
    required this.tenKhuVuc,
    required this.count,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 6, bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.primaryLight.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.location_on_outlined,
            size: 18,
            color: AppColors.primary,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              tenKhuVuc,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              '$count phiếu',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class DateGroupHeader extends StatelessWidget {
  final String dateLabel;

  const DateGroupHeader({
    super.key,
    required this.dateLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 8, left: 2),
      child: Row(
        children: [
          const Icon(
            Icons.calendar_today_rounded,
            size: 14,
            color: AppColors.textSecondary,
          ),
          const SizedBox(width: 6),
          Text(
            dateLabel,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
