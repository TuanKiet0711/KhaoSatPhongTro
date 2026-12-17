import 'package:flutter/foundation.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:khao_sat_nha_tro/shared/utils/storage_helper.dart';

class BaseController extends GetxController {
  final loading = false.obs;

  String get currentMaCtv => StorageHelper.maCtv;
  String get currentHoTen => StorageHelper.hoTen;
  bool get isOfflineDemo => StorageHelper.isOfflineDemo;

  void setLoading(bool value, {String? status}) {
    loading.value = value;
    if (value) {
      EasyLoading.show(status: status ?? 'Đang xử lý...');
    } else {
      EasyLoading.dismiss();
    }
  }

  /// Đã tắt toàn bộ popup/toast thông báo bên trong app theo yêu cầu UI tối giản.
  /// Chỉ log debug khi phát triển; phản hồi nghiệp vụ được hiển thị trực tiếp inline trên màn hình.
  void showSuccess(String title, String message) {
    if (kDebugMode) {
      debugPrint('[SUCCESS] $title: $message');
    }
  }

  void showWarning(String title, String message) {
    if (kDebugMode) {
      debugPrint('[WARNING] $title: $message');
    }
  }

  void showError(String title, String message) {
    if (kDebugMode) {
      debugPrint('[ERROR] $title: $message');
    }
  }
}
