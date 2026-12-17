import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:khao_sat_nha_tro/modules/auth/login_controller.dart';
import 'package:khao_sat_nha_tro/modules/base/base_view.dart';
import 'package:khao_sat_nha_tro/shared/constants/app_colors.dart';
import 'package:khao_sat_nha_tro/shared/constants/storage_constants.dart';
import 'package:khao_sat_nha_tro/shared/utils/validator.dart';
import 'package:khao_sat_nha_tro/shared/widgets/figma_button.dart';
import 'package:khao_sat_nha_tro/shared/widgets/figma_input.dart';

class LoginScreen extends GetView<LoginController> {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BaseView(
      hasWrapper: true,
      useSafeArea: false,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Hero Banner phong cách Figma Screen 1
            Container(
              color: AppColors.primaryLight,
              padding: EdgeInsets.only(
                top: MediaQuery.of(context).padding.top + 28,
                left: 22,
                right: 22,
                bottom: 28,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Khảo sát',
                          style: TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                            height: 1.15,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'nhà trọ\nsinh viên',
                          style: TextStyle(
                            fontSize: 34,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                            height: 1.12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    width: 145,
                    height: 135,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Positioned(
                          right: 8,
                          top: 0,
                          child: Container(
                            width: 66,
                            height: 66,
                            decoration: const BoxDecoration(
                              color: AppColors.accentSun,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                        Positioned(
                          right: 0,
                          bottom: 0,
                          child: SvgPicture.asset(
                            AppAssets.heroHouse,
                            width: 136,
                            height: 118,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(22, 28, 22, 32),
              child: Form(
                key: controller.formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Đăng nhập cộng tác viên',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Nhập mã cộng tác viên và mật khẩu để bắt đầu khảo sát.',
                      style: TextStyle(
                        fontSize: 15,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 24),

                    FigmaInput(
                      label: 'Mã cộng tác viên',
                      controller: controller.maCtvController,
                      hintText: 'VD: CTV01',
                      onChanged: controller.clearError,
                      validator: (v) =>
                          AppValidator.requiredText(v, 'mã cộng tác viên'),
                    ),
                    const SizedBox(height: 18),

                    Obx(
                      () => FigmaInput(
                        label: 'Mật khẩu',
                        controller: controller.matKhauController,
                        hintText: 'Nhập mật khẩu',
                        obscureText: controller.obscurePassword.value,
                        onChanged: controller.clearError,
                        validator: (v) =>
                            AppValidator.requiredText(v, 'mật khẩu'),
                        suffixIcon: IconButton(
                          icon: Icon(
                            controller.obscurePassword.value
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            color: AppColors.textSecondary,
                          ),
                          onPressed: controller.togglePassword,
                        ),
                      ),
                    ),

                    // Thông báo lỗi inline ngay dưới ô mật khẩu (không dùng popup)
                    Obx(() {
                      final err = controller.loginError.value;
                      if (err.isEmpty) return const SizedBox(height: 24);
                      return Padding(
                        padding: const EdgeInsets.only(top: 12, bottom: 18),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Padding(
                              padding: EdgeInsets.only(top: 2),
                              child: Icon(
                                Icons.error_outline_rounded,
                                size: 18,
                                color: AppColors.error,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                err,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.error,
                                  height: 1.35,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),

                    FigmaButton(
                      label: 'Đăng nhập',
                      onPressed: controller.loginOnline,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
