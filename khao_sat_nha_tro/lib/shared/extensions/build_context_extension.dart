import 'package:flutter/material.dart';
import 'package:khao_sat_nha_tro/shared/constants/app_colors.dart';
import 'package:khao_sat_nha_tro/shared/utils/size_config.dart';
import 'package:khao_sat_nha_tro/theme/dimension.dart';

extension BuildContextExtension on BuildContext {
  ColorScheme get colors => Theme.of(this).colorScheme;
  TextTheme get textTheme => Theme.of(this).textTheme;
  AppDimension get d => const AppDimension();
  SizeConfig get s => SizeConfig();

  TextStyle get textHeading => const TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
        height: 1.2,
      );

  TextStyle get textSectionTitle => const TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
        height: 1.25,
      );

  TextStyle get labelLarger => const TextStyle(
        fontSize: 19,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
      );

  TextStyle get label => const TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      );

  TextStyle get textNormal => const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: AppColors.textPrimary,
      );

  TextStyle get textSmall => const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: AppColors.textSecondary,
      );
}
