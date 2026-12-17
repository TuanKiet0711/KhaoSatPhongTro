import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:khao_sat_nha_tro/models/table/nha_tro_table.dart';
import 'package:khao_sat_nha_tro/modules/base/base_controller.dart';
import 'package:khao_sat_nha_tro/modules/base/base_provider.dart';
import 'package:khao_sat_nha_tro/routes/app_pages.dart';
import 'package:khao_sat_nha_tro/shared/constants/enums.dart';

class NhaTroStatusBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<NhaTroStatusController>(() => NhaTroStatusController());
  }
}

class NhaTroStatusController extends BaseController with BaseDbProvider {
  final nhaTro = Rxn<NhaTroTable>();
  final selectedStatus = TrangThaiKhaoSat.dangKhaoSat.obs;
  final ghiChuCtrl = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>? ?? {};
    final maNhaTro = args['maNhaTro']?.toString() ?? '';
    if (maNhaTro.isNotEmpty) {
      _load(maNhaTro);
    }
  }

  Future<void> _load(String maNhaTro) async {
    final data = await nhaTroProvider.getByCode(maNhaTro);
    if (data != null) {
      nhaTro.value = data;
      selectedStatus.value = data.trangThaiKs == 0
          ? TrangThaiKhaoSat.dangKhaoSat
          : data.trangThaiKs;
      ghiChuCtrl.text = data.ghiChu ?? '';
    }
  }

  Future<void> saveAndProceed() async {
    final current = nhaTro.value;
    if (current == null) return;

    current.trangThaiKs = selectedStatus.value;
    current.ghiChu = ghiChuCtrl.text.trim();

    if (selectedStatus.value == TrangThaiKhaoSat.dongCuaVangChu) {
      current.isCompleted = 1;
      current.isSync = 0;
      await nhaTroProvider.update(current);
      Get.back();
      return;
    }

    await nhaTroProvider.update(current);
    await Get.toNamed(
      Routes.QUESTION,
      arguments: {
        'mode': 'edit',
        'maNhaTro': current.maNhaTro,
        'initialStep': current.buocHienTai.clamp(1, 4),
      },
    );
    await _load(current.maNhaTro);
  }

  @override
  void onClose() {
    ghiChuCtrl.dispose();
    super.onClose();
  }
}
