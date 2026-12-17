import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:khao_sat_nha_tro/database/database_helper.dart';
import 'package:khao_sat_nha_tro/modules/base/base_controller.dart';
import 'package:khao_sat_nha_tro/modules/base/base_provider.dart';
import 'package:khao_sat_nha_tro/routes/app_pages.dart';
import 'package:khao_sat_nha_tro/shared/utils/storage_helper.dart';
import 'package:khao_sat_nha_tro/shared/widgets/figma_confirm_dialog.dart';

class SettingBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SettingController>(() => SettingController());
  }
}

class SettingController extends BaseController with BaseDbProvider {
  final totalLocalHouses = 0.obs;
  final pendingSyncCount = 0.obs;

  @override
  void onInit() {
    super.onInit();
    loadStats();
  }

  Future<void> loadStats() async {
    final all = await nhaTroProvider.getAll();
    final pending = await nhaTroProvider.getPendingSync();
    totalLocalHouses.value = all.length;
    pendingSyncCount.value = pending.length;
  }

  Future<void> clearLocalDatabase() async {
    await FigmaConfirmDialog.show(
      title: 'Xóa dữ liệu ngoại tuyến?',
      message:
          'Toàn bộ dữ liệu lưu trên máy (bao gồm bản nháp và phiếu chưa đồng bộ) sẽ bị xóa.',
      cancelLabel: 'Hủy',
      confirmLabel: 'Xóa dữ liệu',
      isDestructive: true,
      icon: Icons.delete_sweep_outlined,
      onConfirm: () async {
        setLoading(true, status: 'Đang xóa dữ liệu...');
        await DatabaseHelper.db.cleanDb();
        await StorageHelper.setDbInitialized(false);
        await loadStats();
        setLoading(false);
        showSuccess('Đã xóa dữ liệu', 'Bạn có thể tải lại danh sách từ Trang chủ.');
      },
    );
  }

  Future<void> logout() async {
    await StorageHelper.clearSession();
    Get.offAllNamed(Routes.LOGIN);
  }
}
