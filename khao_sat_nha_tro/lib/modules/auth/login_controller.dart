import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:khao_sat_nha_tro/api/api_repository.dart';
import 'package:khao_sat_nha_tro/models/request/login_request.dart';
import 'package:khao_sat_nha_tro/modules/base/base_controller.dart';
import 'package:khao_sat_nha_tro/modules/base/base_provider.dart';
import 'package:khao_sat_nha_tro/routes/app_pages.dart';
import 'package:khao_sat_nha_tro/shared/utils/storage_helper.dart';

class LoginController extends BaseController with BaseDbProvider {
  final ApiRepository apiRepository;

  LoginController({required this.apiRepository});

  final formKey = GlobalKey<FormState>();
  final maCtvController = TextEditingController(text: 'CTV01');
  final matKhauController = TextEditingController(text: '123456');

  final obscurePassword = true.obs;
  final loginError = ''.obs;

  @override
  void onClose() {
    maCtvController.dispose();
    matKhauController.dispose();
    super.onClose();
  }

  void togglePassword() => obscurePassword.toggle();

  void clearError([String? _]) {
    if (loginError.value.isNotEmpty) {
      loginError.value = '';
    }
  }

  Future<void> loginOnline() async {
    clearError();
    if (!(formKey.currentState?.validate() ?? false)) return;

    try {
      setLoading(true, status: 'Đang đăng nhập...');
      final res = await apiRepository.login(
        LoginRequest(
          maCtv: maCtvController.text.trim(),
          matKhau: matKhauController.text.trim(),
          deviceId: StorageHelper.deviceId,
        ),
      );

      if (res.isSuccess && res.data != null) {
        final data = res.data!;
        await StorageHelper.setToken(data.accessToken);
        await StorageHelper.setMaCtv(data.maCtv);
        await StorageHelper.setHoTen(data.hoTen);
        await StorageHelper.setSoDienThoai(data.soDienThoai ?? '');
        await StorageHelper.setOfflineDemo(false);

        setLoading(false);
        Get.offAllNamed(Routes.MAIN);
      } else {
        setLoading(false);
        loginError.value = res.message.isNotEmpty
            ? res.message
            : 'Sai mã cộng tác viên hoặc mật khẩu.';
      }
    } catch (e) {
      setLoading(false);
      loginError.value = 'Không thể đăng nhập lúc này. Vui lòng thử lại.';
    }
  }
}
