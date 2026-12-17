import 'package:flutter/material.dart';
import 'package:khao_sat_nha_tro/shared/constants/app_colors.dart';

class FigmaDropdownOption<T> {
  final T value;
  final String label;
  final String? subtitle;

  const FigmaDropdownOption({
    required this.value,
    required this.label,
    this.subtitle,
  });
}

/// Dropdown chuẩn phong cách Figma: mở menu bo tròn mềm NGAY PHÍA DƯỚI ô chọn,
/// không bao giờ đè che mất ô input.
class FigmaDropdown<T> extends StatelessWidget {
  final String? label;
  final T value;
  final List<FigmaDropdownOption<T>> options;
  final ValueChanged<T> onChanged;
  final String hintText;

  const FigmaDropdown({
    super.key,
    this.label,
    required this.value,
    required this.options,
    required this.onChanged,
    this.hintText = 'Chọn mục',
  });

  @override
  Widget build(BuildContext context) {
    final selected = options.cast<FigmaDropdownOption<T>?>().firstWhere(
          (o) => o?.value == value,
          orElse: () => null,
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null) ...[
          Text(
            label!,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
        ],
        LayoutBuilder(
          builder: (context, constraints) {
            return MenuAnchor(
              alignmentOffset: const Offset(0, 6),
              style: MenuStyle(
                backgroundColor: WidgetStateProperty.all(AppColors.surface),
                surfaceTintColor: WidgetStateProperty.all(Colors.transparent),
                elevation: WidgetStateProperty.all(8),
                shadowColor: WidgetStateProperty.all(
                  Colors.black.withValues(alpha: 0.14),
                ),
                padding: WidgetStateProperty.all(
                  const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                ),
                fixedSize: WidgetStateProperty.all(
                  Size(constraints.maxWidth, double.nan),
                ),
                maximumSize: WidgetStateProperty.all(
                  Size(constraints.maxWidth, 260),
                ),
                shape: WidgetStateProperty.all(
                  RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: const BorderSide(
                      color: AppColors.borderCard,
                      width: 1,
                    ),
                  ),
                ),
              ),
              menuChildren: options.map((opt) {
                final isSelected = opt.value == value;
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: MenuItemButton(
                    onPressed: () => onChanged(opt.value),
                    style: ButtonStyle(
                      backgroundColor: WidgetStateProperty.resolveWith((states) {
                        if (isSelected) return AppColors.primaryLight;
                        if (states.contains(WidgetState.hovered) ||
                            states.contains(WidgetState.pressed)) {
                          return AppColors.background;
                        }
                        return Colors.transparent;
                      }),
                      padding: WidgetStateProperty.all(
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                      ),
                      shape: WidgetStateProperty.all(
                        RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    child: SizedBox(
                      width: constraints.maxWidth - 36,
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  opt.label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: isSelected
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    color: isSelected
                                        ? AppColors.primary
                                        : AppColors.textPrimary,
                                  ),
                                ),
                                if (opt.subtitle != null &&
                                    opt.subtitle!.isNotEmpty) ...[
                                  const SizedBox(height: 2),
                                  Text(
                                    opt.subtitle!,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          if (isSelected)
                            const Icon(
                              Icons.check_rounded,
                              size: 20,
                              color: AppColors.primary,
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
              builder: (context, menuController, child) {
                final isOpen = menuController.isOpen;
                return InkWell(
                  onTap: () {
                    FocusScope.of(context).unfocus();
                    if (isOpen) {
                      menuController.close();
                    } else {
                      menuController.open();
                    }
                  },
                  borderRadius: BorderRadius.circular(13),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 15,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(13),
                      border: Border.all(
                        color: isOpen
                            ? AppColors.primary
                            : AppColors.borderInput,
                        width: isOpen ? 1.8 : 1.2,
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            selected?.label ?? hintText,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w500,
                              color: selected != null
                                  ? AppColors.textPrimary
                                  : AppColors.textSecondary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        AnimatedRotation(
                          turns: isOpen ? 0.5 : 0,
                          duration: const Duration(milliseconds: 180),
                          child: Icon(
                            Icons.keyboard_arrow_down_rounded,
                            color: isOpen
                                ? AppColors.primary
                                : AppColors.textSecondary,
                            size: 24,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ],
    );
  }
}
