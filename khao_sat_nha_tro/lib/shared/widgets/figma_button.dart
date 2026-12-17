import 'package:flutter/material.dart';
import 'package:khao_sat_nha_tro/shared/constants/app_colors.dart';

enum FigmaButtonVariant { primary, softMint, outlined }

class FigmaButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final FigmaButtonVariant variant;
  final double height;
  final double borderRadius;
  final Widget? leading;
  final Widget? trailing;

  const FigmaButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = FigmaButtonVariant.primary,
    this.height = 58,
    this.borderRadius = 16,
    this.leading,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    Color bgColor;
    Color fgColor;
    BorderSide side;

    switch (variant) {
      case FigmaButtonVariant.primary:
        bgColor = AppColors.primary;
        fgColor = Colors.white;
        side = const BorderSide(color: AppColors.primary, width: 1);
        break;
      case FigmaButtonVariant.softMint:
        bgColor = AppColors.primaryLight;
        fgColor = AppColors.primary;
        side = BorderSide.none;
        break;
      case FigmaButtonVariant.outlined:
        bgColor = AppColors.surface;
        fgColor = AppColors.primary;
        side = const BorderSide(color: AppColors.primary, width: 1.4);
        break;
    }

    return SizedBox(
      width: double.infinity,
      height: height,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: bgColor,
          foregroundColor: fgColor,
          elevation: 0,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius),
            side: side,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (leading != null) ...[
              leading!,
              const SizedBox(width: 8),
            ],
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: fgColor,
                ),
              ),
            ),
            if (trailing != null) ...[
              const SizedBox(width: 8),
              trailing!,
            ],
          ],
        ),
      ),
    );
  }
}
