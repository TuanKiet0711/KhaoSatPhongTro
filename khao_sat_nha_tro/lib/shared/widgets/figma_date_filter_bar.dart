import 'package:flutter/material.dart';
import 'package:khao_sat_nha_tro/shared/constants/app_colors.dart';
import 'package:khao_sat_nha_tro/shared/utils/validator.dart';

/// Thanh chọn lọc nhanh theo ngày (1 nút lịch gọn, không có chip Hôm nay/Hôm qua)
class FigmaDateFilterBar extends StatelessWidget {
  final DateTime? selectedDate;
  final ValueChanged<DateTime?> onDateChanged;
  final EdgeInsetsGeometry padding;

  const FigmaDateFilterBar({
    super.key,
    required this.selectedDate,
    required this.onDateChanged,
    this.padding = EdgeInsets.zero,
  });

  static bool matchesDate({
    required String? isoDate,
    required DateTime? selectedDate,
  }) {
    if (selectedDate == null) return true;
    return AppValidator.isSameDay(isoDate, selectedDate);
  }

  Future<void> _pickDate(BuildContext context) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      locale: const Locale('vi', 'VN'),
      initialDate: selectedDate ?? now,
      firstDate: DateTime(2023),
      lastDate: DateTime(now.year + 1, 12, 31),
      helpText: 'Chọn ngày khảo sát',
      cancelText: 'Hủy',
      confirmText: 'Chọn',
      fieldLabelText: 'Nhập ngày',
      fieldHintText: 'dd/mm/yyyy',
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              surface: AppColors.surface,
              onSurface: AppColors.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      onDateChanged(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasDate = selectedDate != null;

    return Padding(
      padding: padding,
      child: Material(
        color: hasDate ? AppColors.primaryLight : AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(13),
          side: BorderSide(
            color: hasDate ? AppColors.primary : AppColors.borderInput,
            width: 1.3,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _pickDate(context),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 13,
            ),
            child: Row(
              children: [
                Icon(
                  Icons.calendar_today_rounded,
                  size: 18,
                  color: hasDate
                      ? AppColors.primary
                      : AppColors.textSecondary,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    hasDate
                        ? 'Ngày ${AppValidator.formatDateOnly(selectedDate!)}'
                        : 'Tìm kiếm theo ngày...',
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: hasDate ? FontWeight.w700 : FontWeight.w500,
                      color: hasDate
                          ? AppColors.primary
                          : AppColors.textSecondary,
                    ),
                  ),
                ),
                if (hasDate)
                  GestureDetector(
                    onTap: () => onDateChanged(null),
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.close_rounded,
                        size: 14,
                        color: Colors.white,
                      ),
                    ),
                  )
                else
                  const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: 21,
                    color: AppColors.textSecondary,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
