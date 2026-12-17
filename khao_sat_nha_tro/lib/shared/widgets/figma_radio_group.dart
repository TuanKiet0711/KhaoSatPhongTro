import 'package:flutter/material.dart';
import 'package:khao_sat_nha_tro/shared/constants/app_colors.dart';

class FigmaChoiceOption<T> {
  final T value;
  final String label;
  final String? subtitle;

  const FigmaChoiceOption({
    required this.value,
    required this.label,
    this.subtitle,
  });
}

/// Thẻ chọn 1 đáp án dạng ô tròn chuẩn phong cách Figma
class FigmaRadioTile extends StatelessWidget {
  final String label;
  final String? subtitle;
  final bool selected;
  final VoidCallback onTap;
  final bool compact;

  const FigmaRadioTile({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.subtitle,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        width: double.infinity,
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 12 : 16,
          vertical: compact ? 13 : 16,
        ),
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryLight : AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.borderUnchecked,
            width: selected ? 1.5 : 1.0,
          ),
        ),
        child: Row(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              width: compact ? 22 : 26,
              height: compact ? 22 : 26,
              decoration: BoxDecoration(
                color: selected ? AppColors.primary : AppColors.surface,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.primary, width: 1.6),
              ),
              alignment: Alignment.center,
              child: selected
                  ? Text(
                      '✓',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: compact ? 13 : 15,
                        fontWeight: FontWeight.w700,
                        height: 1,
                      ),
                    )
                  : null,
            ),
            SizedBox(width: compact ? 10 : 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: compact ? 14.5 : 17,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                      color: AppColors.textPrimary,
                      height: 1.25,
                    ),
                  ),
                  if (subtitle != null && subtitle!.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Nhóm câu hỏi trắc nghiệm tích chọn ô tròn (hỗ trợ 1 cột hoặc lưới 2 cột gọn)
class FigmaRadioGroup<T> extends StatelessWidget {
  final String title;
  final String? helperText;
  final T value;
  final List<FigmaChoiceOption<T>> options;
  final ValueChanged<T> onChanged;
  final int columns;

  const FigmaRadioGroup({
    super.key,
    required this.title,
    required this.value,
    required this.options,
    required this.onChanged,
    this.helperText,
    this.columns = 2,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        if (helperText != null && helperText!.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            helperText!,
            style: const TextStyle(
              fontSize: 13.5,
              color: AppColors.warning,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
        const SizedBox(height: 10),
        if (columns == 1)
          Column(
            children: options
                .map(
                  (opt) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: FigmaRadioTile(
                      label: opt.label,
                      subtitle: opt.subtitle,
                      selected: opt.value == value,
                      onTap: () => onChanged(opt.value),
                    ),
                  ),
                )
                .toList(),
          )
        else
          _buildTwoColumnGrid(),
      ],
    );
  }

  Widget _buildTwoColumnGrid() {
    final rows = <Widget>[];
    for (int i = 0; i < options.length; i += 2) {
      final first = options[i];
      final second = i + 1 < options.length ? options[i + 1] : null;
      rows.add(
        Padding(
          padding: EdgeInsets.only(bottom: i + 2 < options.length ? 8 : 0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: FigmaRadioTile(
                  label: first.label,
                  subtitle: first.subtitle,
                  selected: first.value == value,
                  compact: true,
                  onTap: () => onChanged(first.value),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: second != null
                    ? FigmaRadioTile(
                        label: second.label,
                        subtitle: second.subtitle,
                        selected: second.value == value,
                        compact: true,
                        onTap: () => onChanged(second.value),
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      );
    }
    return Column(children: rows);
  }
}
