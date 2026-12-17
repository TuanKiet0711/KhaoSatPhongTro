import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:khao_sat_nha_tro/shared/constants/app_colors.dart';

class FigmaInput extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String? hintText;
  final String? suffixUnit;
  final TextInputType keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged;
  final bool obscureText;
  final int maxLines;
  final Widget? suffixIcon;
  final String? helperText;

  const FigmaInput({
    super.key,
    required this.label,
    required this.controller,
    this.hintText,
    this.suffixUnit,
    this.keyboardType = TextInputType.text,
    this.inputFormatters,
    this.validator,
    this.onChanged,
    this.obscureText = false,
    this.maxLines = 1,
    this.suffixIcon,
    this.helperText,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          validator: validator,
          onChanged: onChanged,
          obscureText: obscureText,
          maxLines: maxLines,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w400,
            color: AppColors.textPrimary,
          ),
          decoration: InputDecoration(
            hintText: hintText,
            helperText: helperText,
            helperStyle: const TextStyle(
              color: AppColors.warning,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
            suffixIcon: suffixIcon ??
                (suffixUnit != null
                    ? Padding(
                        padding: const EdgeInsets.only(right: 16),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              suffixUnit!,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      )
                    : null),
          ),
        ),
      ],
    );
  }
}
